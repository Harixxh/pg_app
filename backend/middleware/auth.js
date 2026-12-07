const jwt = require('jsonwebtoken');
const User = require('../models/User');
const Owner = require('../models/Owner');

const protect = async (req, res, next) => {
  try {
    const authHeader = req.headers.authorization || '';
    if (!authHeader.startsWith('Bearer ')) {
      return res.status(401).json({ message: 'Not authorized, missing token' });
    }

    const token = authHeader.split(' ')[1];
    const decoded = jwt.verify(
      token,
      process.env.JWT_SECRET || 'dev_secret_change_me'
    );

    if (decoded.role === 'owner') {
      const owner = await Owner.findById(decoded.id).select('-passwordHash');
      if (!owner) {
        return res.status(401).json({ message: 'Owner account not found' });
      }
      req.user = owner;
      req.role = 'owner';
    } else {
      const user = await User.findById(decoded.id).select('-passwordHash');
      if (!user) {
        return res.status(401).json({ message: 'User account not found' });
      }
      req.user = user;
      req.role = 'user';
    }

    next();
  } catch (err) {
    return res.status(401).json({ message: 'Not authorized, invalid token' });
  }
};

const requireRole = (...roles) => (req, res, next) => {
  if (!req.role || !roles.includes(req.role)) {
    return res.status(403).json({
      message: `Forbidden: requires role ${roles.join(' or ')}`,
    });
  }
  next();
};

module.exports = { protect, requireRole };
