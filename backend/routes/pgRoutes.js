const express = require('express');
const { body } = require('express-validator');
const {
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
} = require('../controllers/pgController');
const { protect, requireRole } = require('../middleware/auth');
const { upload } = require('../middleware/upload');
const { validateRequest } = require('../middleware/validate');

const router = express.Router();

router.get('/nearby', getNearbyPgs);
router.get('/featured/week', getPgOfTheWeek);
router.get('/latest', getLatestPg);
router.get('/', getAllPgs);
router.post('/compare', comparePgs);
router.get('/:id', getPgById);

router.post(
  '/',
  protect,
  requireRole('owner'),
  upload.array('photos', 10),
  [
    body('name').notEmpty().withMessage('PG name is required'),
    body('contact')
      .matches(/^\d{10}$/)
      .withMessage('Contact must be 10 digits'),
    body('address').notEmpty().withMessage('Address is required'),
    body('rentMin').isNumeric().withMessage('rentMin must be numeric'),
    body('rentMax').isNumeric().withMessage('rentMax must be numeric'),
    body('genderType')
      .isIn(['Boys', 'Girls', 'Unisex'])
      .withMessage('genderType must be Boys, Girls, or Unisex'),
    body('roomType')
      .isIn(['AC', 'Non-AC', 'Both'])
      .withMessage('roomType must be AC, Non-AC, or Both'),
    body('food')
      .isIn(['With', 'Without'])
      .withMessage('food must be With or Without'),
  ],
  validateRequest,
  createPg
);

router.put(
  '/:id',
  protect,
  requireRole('owner'),
  upload.array('photos', 10),
  updatePg
);

router.delete('/:id', protect, requireRole('owner'), deletePg);

router.post('/:id/reviews', protect, requireRole('user'), addReview);

module.exports = router;
