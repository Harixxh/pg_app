const express = require('express');
const { body } = require('express-validator');
const { signup, login } = require('../controllers/authController');
const { upload } = require('../middleware/upload');
const { validateRequest } = require('../middleware/validate');

const router = express.Router();

router.post(
  '/signup',
  upload.array('photos', 10),
  [
    body('email').isEmail().withMessage('Valid email is required'),
    body('password')
      .isLength({ min: 6 })
      .withMessage('Password must be at least 6 characters'),
    body('role')
      .optional()
      .isIn(['user', 'owner'])
      .withMessage('Role must be user or owner'),
  ],
  validateRequest,
  signup
);

router.post(
  '/login',
  [
    body('email').isEmail().withMessage('Valid email is required'),
    body('password').notEmpty().withMessage('Password is required'),
    body('role')
      .optional()
      .isIn(['user', 'owner'])
      .withMessage('Role must be user or owner'),
  ],
  validateRequest,
  login
);

module.exports = router;
