const express = require('express');
const {
  addFavourite,
  removeFavourite,
  getFavourites,
  getFavouriteCount,
} = require('../controllers/favouriteController');
const { protect, requireRole } = require('../middleware/auth');

const router = express.Router();

router.get('/count', protect, requireRole('owner'), getFavouriteCount);
router.get('/', protect, requireRole('user'), getFavourites);
router.post('/:pgId', protect, requireRole('user'), addFavourite);
router.delete('/:pgId', protect, requireRole('user'), removeFavourite);

module.exports = router;
