const User = require('../models/User');
const Owner = require('../models/Owner');
const { asyncHandler } = require('../middleware/errorHandler');

const getMe = asyncHandler(async (req, res) => {
  if (req.role === 'owner') {
    const owner = await Owner.findById(req.user._id)
      .select('-passwordHash')
      .populate('pg');
    return res.json({ success: true, role: 'owner', user: owner });
  }

  const user = await User.findById(req.user._id).select('-passwordHash');
  return res.json({ success: true, role: 'user', user });
});

const updateMe = asyncHandler(async (req, res) => {
  if (req.role === 'owner') {
    const owner = await Owner.findById(req.user._id);
    if (!owner) return res.status(404).json({ message: 'Owner not found' });

    if (req.body.email) owner.email = req.body.email.toLowerCase().trim();
    if (req.body.fcmToken !== undefined) owner.fcmToken = req.body.fcmToken;
    await owner.save();

    const populated = await Owner.findById(owner._id)
      .select('-passwordHash')
      .populate('pg');
    return res.json({ success: true, role: 'owner', user: populated });
  }

  const user = await User.findById(req.user._id);
  if (!user) return res.status(404).json({ message: 'User not found' });

  const allowedFields = [
    'name',
    'dob',
    'address',
    'phone',
    'gender',
    'occupation',
    'education',
    'employment',
    'fcmToken',
  ];

  for (const field of allowedFields) {
    if (req.body[field] !== undefined) {
      user[field] = req.body[field];
    }
  }

  await user.save();
  return res.json({
    success: true,
    role: 'user',
    user: user.toSafeObject(),
  });
});

module.exports = { getMe, updateMe };
