const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const User = require('../models/User');
const Owner = require('../models/Owner');
const PG = require('../models/PG');
const { asyncHandler } = require('../middleware/errorHandler');
const { extractPhotoUrls } = require('../middleware/upload');
const { sendNewPgNotification } = require('../services/fcmService');

const signToken = (id, role) =>
  jwt.sign({ id, role }, process.env.JWT_SECRET || 'dev_secret_change_me', {
    expiresIn: process.env.JWT_EXPIRES_IN || '7d',
  });

const parseArrayField = (val) => {
  if (Array.isArray(val)) return val;
  if (typeof val === 'string') {
    const trimmed = val.trim();
    if (!trimmed) return [];
    if (trimmed.startsWith('[')) {
      try {
        return JSON.parse(trimmed);
      } catch (_) {
        return [];
      }
    }
    return trimmed
      .split(',')
      .map((s) => s.trim())
      .filter(Boolean);
  }
  return [];
};

const signup = asyncHandler(async (req, res) => {
  const role = (req.body.role || 'user').toLowerCase();
  const { email, password } = req.body;

  if (!email || !password) {
    return res.status(400).json({ message: 'Email and password are required' });
  }

  const normalizedEmail = email.toLowerCase().trim();
  const passwordHash = await bcrypt.hash(password, 10);

  if (role === 'owner') {
    const existingOwner = await Owner.findOne({ email: normalizedEmail });
    if (existingOwner) {
      return res.status(409).json({ message: 'Owner email already registered' });
    }

    const owner = await Owner.create({
      email: normalizedEmail,
      passwordHash,
      role: 'owner',
      fcmToken: req.body.fcmToken || '',
    });

    // If owner signup also includes PG details, create the PG immediately
    let createdPg = null;
    const pgName = req.body.pgName || req.body.name;
    if (pgName && req.body.address && req.body.contact) {
      const lat = Number(req.body.lat);
      const lng = Number(req.body.lng);
      if (Number.isNaN(lat) || Number.isNaN(lng)) {
        await Owner.findByIdAndDelete(owner._id);
        return res
          .status(400)
          .json({ message: 'Valid lat and lng are required for PG location' });
      }

      const sharing = parseArrayField(req.body.sharing).map(Number).filter((n) => !Number.isNaN(n));
      const features = parseArrayField(req.body.features);
      const uploadedPhotos = extractPhotoUrls(req);
      const bodyPhotos = parseArrayField(req.body.photos);
      const photos = [...uploadedPhotos, ...bodyPhotos];

      createdPg = await PG.create({
        owner: owner._id,
        name: pgName.trim(),
        contact: req.body.contact.trim(),
        email: normalizedEmail,
        address: req.body.address.trim(),
        location: { type: 'Point', coordinates: [lng, lat] },
        rentMin: Number(req.body.rentMin),
        rentMax: Number(req.body.rentMax),
        genderType: req.body.genderType,
        sharing: sharing.length ? sharing : [1, 2],
        roomType: req.body.roomType,
        food: req.body.food,
        features,
        photos,
      });

      owner.pg = createdPg._id;
      await owner.save();
      sendNewPgNotification(createdPg).catch(() => {});
    }

    const token = signToken(owner._id, 'owner');
    const ownerObj = owner.toSafeObject();
    if (createdPg) ownerObj.pg = createdPg;

    return res.status(201).json({
      success: true,
      token,
      role: 'owner',
      user: ownerObj,
    });
  }

  // Default: user signup
  const existingUser = await User.findOne({ email: normalizedEmail });
  if (existingUser) {
    return res.status(409).json({ message: 'User email already registered' });
  }

  const { name, dob, address, phone, gender, occupation } = req.body;
  if (!name || !dob || !address || !phone || !gender || !occupation) {
    return res.status(400).json({
      message: 'Name, dob, address, phone, gender, and occupation are required',
    });
  }

  const education =
    typeof req.body.education === 'string'
      ? JSON.parse(req.body.education)
      : req.body.education || {
          college: req.body.college || '',
          course: req.body.course || '',
          year: req.body.year || '',
        };

  const employment =
    typeof req.body.employment === 'string'
      ? JSON.parse(req.body.employment)
      : req.body.employment || {
          experienceYears: Number(req.body.experienceYears || 0),
          company: req.body.company || '',
        };

  const user = await User.create({
    name: name.trim(),
    dob: new Date(dob),
    email: normalizedEmail,
    address: address.trim(),
    phone: phone.trim(),
    gender,
    occupation,
    education: occupation === 'Studying' ? education : { college: '', course: '', year: '' },
    employment: occupation === 'Employee' ? employment : { experienceYears: 0, company: '' },
    passwordHash,
    role: 'user',
    fcmToken: req.body.fcmToken || '',
  });

  const token = signToken(user._id, 'user');
  return res.status(201).json({
    success: true,
    token,
    role: 'user',
    user: user.toSafeObject(),
  });
});

const login = asyncHandler(async (req, res) => {
  const { email, password, fcmToken } = req.body;
  const role = (req.body.role || 'user').toLowerCase();

  if (!email || !password) {
    return res.status(400).json({ message: 'Email and password are required' });
  }

  const normalizedEmail = email.toLowerCase().trim();

  if (role === 'owner') {
    const owner = await Owner.findOne({ email: normalizedEmail }).populate('pg');
    if (!owner) {
      return res.status(401).json({ message: 'Invalid owner credentials' });
    }
    const isMatch = await bcrypt.compare(password, owner.passwordHash);
    if (!isMatch) {
      return res.status(401).json({ message: 'Invalid owner credentials' });
    }

    if (fcmToken) {
      owner.fcmToken = fcmToken;
      await owner.save();
    }

    const token = signToken(owner._id, 'owner');
    return res.json({
      success: true,
      token,
      role: 'owner',
      user: owner.toSafeObject(),
    });
  }

  const user = await User.findOne({ email: normalizedEmail });
  if (!user) {
    return res.status(401).json({ message: 'Invalid user credentials' });
  }
  const isMatch = await bcrypt.compare(password, user.passwordHash);
  if (!isMatch) {
    return res.status(401).json({ message: 'Invalid user credentials' });
  }

  if (fcmToken) {
    user.fcmToken = fcmToken;
    await user.save();
  }

  const token = signToken(user._id, 'user');
  return res.json({
    success: true,
    token,
    role: 'user',
    user: user.toSafeObject(),
  });
});

module.exports = { signup, login };
