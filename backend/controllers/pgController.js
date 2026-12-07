const PG = require('../models/PG');
const Owner = require('../models/Owner');
const { asyncHandler } = require('../middleware/errorHandler');
const { extractPhotoUrls } = require('../middleware/upload');
const { sendNewPgNotification } = require('../services/fcmService');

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

const getNearbyPgs = asyncHandler(async (req, res) => {
  const lat = Number(req.query.lat);
  const lng = Number(req.query.lng);
  const radiusKm = Number(req.query.radius || 10);

  if (Number.isNaN(lat) || Number.isNaN(lng)) {
    return res
      .status(400)
      .json({ message: 'Valid lat and lng query parameters are required' });
  }

  const maxDistanceMeters = Math.max(1, radiusKm) * 1000;

  const pgs = await PG.find({
    location: {
      $near: {
        $geometry: { type: 'Point', coordinates: [lng, lat] },
        $maxDistance: maxDistanceMeters,
      },
    },
  }).limit(50);

  res.json({ success: true, count: pgs.length, pgs });
});

const getAllPgs = asyncHandler(async (req, res) => {
  const { gender, roomType, food, sharing, minRent, maxRent, q, sort } = req.query;
  const filter = {};

  if (gender) filter.genderType = gender;
  if (roomType) filter.roomType = roomType;
  if (food) filter.food = food;

  if (sharing) {
    const sharingNums = String(sharing)
      .split(',')
      .map(Number)
      .filter((n) => !Number.isNaN(n));
    if (sharingNums.length > 0) {
      filter.sharing = { $in: sharingNums };
    }
  }

  if (minRent || maxRent) {
    if (minRent) filter.rentMax = { ...(filter.rentMax || {}), $gte: Number(minRent) };
    if (maxRent) filter.rentMin = { ...(filter.rentMin || {}), $lte: Number(maxRent) };
  }

  if (q && String(q).trim()) {
    const regex = new RegExp(String(q).trim(), 'i');
    filter.$or = [{ name: regex }, { address: regex }];
  }

  let sortOption = { createdAt: -1 };
  if (sort === 'rentAsc') sortOption = { rentMin: 1 };
  else if (sort === 'rentDesc') sortOption = { rentMax: -1 };
  else if (sort === 'rating') sortOption = { averageRating: -1, favouriteCount: -1 };

  const pgs = await PG.find(filter).sort(sortOption);
  res.json({ success: true, count: pgs.length, pgs });
});

const getPgOfTheWeek = asyncHandler(async (_req, res) => {
  let pg = await PG.findOne({ isPgOfTheWeek: true });
  if (!pg) {
    pg = await PG.findOne().sort({ averageRating: -1, favouriteCount: -1, createdAt: -1 });
  }
  res.json({ success: true, pg });
});

const getLatestPg = asyncHandler(async (_req, res) => {
  const pg = await PG.findOne().sort({ createdAt: -1 });
  res.json({ success: true, pg });
});

const getPgById = asyncHandler(async (req, res) => {
  const pg = await PG.findById(req.params.id);
  if (!pg) {
    return res.status(404).json({ message: 'PG not found' });
  }
  res.json({ success: true, pg });
});

const createPg = asyncHandler(async (req, res) => {
  const existingOwner = await Owner.findById(req.user._id);
  if (!existingOwner) {
    return res.status(404).json({ message: 'Owner not found' });
  }
  if (existingOwner.pg) {
    const existingPg = await PG.findById(existingOwner.pg);
    if (existingPg) {
      return res
        .status(400)
        .json({ message: 'Owner already has a PG listed. Use PUT /api/pgs/:id to update it.' });
    }
    // Stale reference (e.g. PG deleted directly in DB) — clear it
    existingOwner.pg = null;
    await existingOwner.save();
  }

  const lat = Number(req.body.lat);
  const lng = Number(req.body.lng);
  if (Number.isNaN(lat) || Number.isNaN(lng)) {
    return res.status(400).json({ message: 'Valid lat and lng are required' });
  }

  const sharing = parseArrayField(req.body.sharing)
    .map(Number)
    .filter((n) => !Number.isNaN(n));
  const features = parseArrayField(req.body.features);
  const uploadedPhotos = extractPhotoUrls(req);
  const bodyPhotos = parseArrayField(req.body.photos);
  const photos = [...uploadedPhotos, ...bodyPhotos];

  const pg = await PG.create({
    owner: existingOwner._id,
    name: req.body.name.trim(),
    contact: req.body.contact.trim(),
    email: (req.body.email || existingOwner.email).toLowerCase().trim(),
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

  existingOwner.pg = pg._id;
  await existingOwner.save();

  // Trigger FCM notification asynchronously
  sendNewPgNotification(pg).catch(() => {});

  res.status(201).json({ success: true, pg });
});

const updatePg = asyncHandler(async (req, res) => {
  const pg = await PG.findById(req.params.id);
  if (!pg) {
    return res.status(404).json({ message: 'PG not found' });
  }

  if (pg.owner.toString() !== req.user._id.toString()) {
    return res.status(403).json({ message: 'You can only update your own PG' });
  }

  const scalarFields = [
    'name',
    'contact',
    'email',
    'address',
    'genderType',
    'roomType',
    'food',
  ];
  for (const field of scalarFields) {
    if (req.body[field] !== undefined) {
      pg[field] = String(req.body[field]).trim();
    }
  }

  if (req.body.rentMin !== undefined) pg.rentMin = Number(req.body.rentMin);
  if (req.body.rentMax !== undefined) pg.rentMax = Number(req.body.rentMax);

  if (req.body.lat !== undefined && req.body.lng !== undefined) {
    const lat = Number(req.body.lat);
    const lng = Number(req.body.lng);
    if (!Number.isNaN(lat) && !Number.isNaN(lng)) {
      pg.location = { type: 'Point', coordinates: [lng, lat] };
    }
  }

  if (req.body.sharing !== undefined) {
    const sharing = parseArrayField(req.body.sharing)
      .map(Number)
      .filter((n) => !Number.isNaN(n));
    if (sharing.length > 0) pg.sharing = sharing;
  }

  if (req.body.features !== undefined) {
    pg.features = parseArrayField(req.body.features);
  }

  const uploadedPhotos = extractPhotoUrls(req);
  const existingPhotos =
    req.body.existingPhotos !== undefined
      ? parseArrayField(req.body.existingPhotos)
      : pg.photos;
  const bodyPhotos = req.body.photos !== undefined ? parseArrayField(req.body.photos) : [];

  if (uploadedPhotos.length > 0 || req.body.existingPhotos !== undefined || req.body.photos !== undefined) {
    pg.photos = [...existingPhotos, ...uploadedPhotos, ...bodyPhotos];
  }

  await pg.save();
  res.json({ success: true, pg });
});

const deletePg = asyncHandler(async (req, res) => {
  const pg = await PG.findById(req.params.id);
  if (!pg) {
    return res.status(404).json({ message: 'PG not found' });
  }

  if (pg.owner.toString() !== req.user._id.toString()) {
    return res.status(403).json({ message: 'You can only delete your own PG' });
  }

  await PG.findByIdAndDelete(pg._id);
  await Owner.findByIdAndUpdate(req.user._id, { pg: null });
  const User = require('../models/User');
  await User.updateMany(
    { favourites: pg._id },
    { $pull: { favourites: pg._id } }
  );

  res.json({ success: true, message: 'PG deleted successfully' });
});

const comparePgs = asyncHandler(async (req, res) => {
  const { ids } = req.body;
  if (!Array.isArray(ids) || ids.length < 2) {
    return res
      .status(400)
      .json({ message: 'Provide at least 2 PG ids to compare' });
  }

  const pgs = await PG.find({ _id: { $in: ids } });
  res.json({ success: true, count: pgs.length, pgs });
});

const addReview = asyncHandler(async (req, res) => {
  const { rating, comment } = req.body;
  const numericRating = Number(rating);
  if (Number.isNaN(numericRating) || numericRating < 1 || numericRating > 5) {
    return res.status(400).json({ message: 'Rating must be between 1 and 5' });
  }

  const pg = await PG.findById(req.params.id);
  if (!pg) {
    return res.status(404).json({ message: 'PG not found' });
  }

  const existingIndex = pg.reviews.findIndex(
    (r) => r.user.toString() === req.user._id.toString()
  );

  if (existingIndex >= 0) {
    pg.reviews[existingIndex].rating = numericRating;
    pg.reviews[existingIndex].comment = (comment || '').trim();
    pg.reviews[existingIndex].userName = req.user.name || 'User';
  } else {
    pg.reviews.push({
      user: req.user._id,
      userName: req.user.name || 'User',
      rating: numericRating,
      comment: (comment || '').trim(),
    });
  }

  pg.reviewCount = pg.reviews.length;
  pg.averageRating =
    pg.reviewCount > 0
      ? Number(
          (
            pg.reviews.reduce((sum, r) => sum + r.rating, 0) / pg.reviewCount
          ).toFixed(1)
        )
      : 0;

  await pg.save();
  res.status(201).json({ success: true, pg });
});

module.exports = {
  getNearbyPgs,
  getAllPgs,
  getPgOfTheWeek,
  getLatestPg,
  getPgById,
  createPg,
  updatePg,
  deletePg,
  comparePgs,
  addReview,
};
