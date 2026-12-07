const User = require('../models/User');
const Owner = require('../models/Owner');
const PG = require('../models/PG');
const { asyncHandler } = require('../middleware/errorHandler');

const addFavourite = asyncHandler(async (req, res) => {
  const { pgId } = req.params;
  const pg = await PG.findById(pgId);
  if (!pg) {
    return res.status(404).json({ message: 'PG not found' });
  }

  const user = await User.findById(req.user._id);
  const alreadyFav = user.favourites.some((id) => id.toString() === pgId);

  if (!alreadyFav) {
    user.favourites.push(pg._id);
    await user.save();
    pg.favouriteCount = (pg.favouriteCount || 0) + 1;
    await pg.save();
  }

  res.json({
    success: true,
    favourites: user.favourites,
    favouriteCount: pg.favouriteCount,
  });
});

const removeFavourite = asyncHandler(async (req, res) => {
  const { pgId } = req.params;
  const user = await User.findById(req.user._id);
  const wasFav = user.favourites.some((id) => id.toString() === pgId);

  if (wasFav) {
    user.favourites = user.favourites.filter((id) => id.toString() !== pgId);
    await user.save();

    const pg = await PG.findById(pgId);
    if (pg) {
      pg.favouriteCount = Math.max(0, (pg.favouriteCount || 0) - 1);
      await pg.save();
    }
  }

  res.json({
    success: true,
    favourites: user.favourites,
  });
});

const getFavourites = asyncHandler(async (req, res) => {
  const user = await User.findById(req.user._id).populate('favourites');
  res.json({
    success: true,
    count: user.favourites.length,
    favourites: user.favourites,
  });
});

// PRIVACY RULE: Never return any user name, contact, or personal details to owners — only an integer count.
const getFavouriteCount = asyncHandler(async (req, res) => {
  const owner = await Owner.findById(req.user._id);
  if (!owner || !owner.pg) {
    return res.json({ success: true, pgId: null, favouriteCount: 0 });
  }

  const pg = await PG.findById(owner.pg).select('_id favouriteCount');
  if (!pg) {
    return res.json({ success: true, pgId: null, favouriteCount: 0 });
  }

  return res.json({
    success: true,
    pgId: pg._id,
    favouriteCount: pg.favouriteCount || 0,
  });
});

module.exports = {
  addFavourite,
  removeFavourite,
  getFavourites,
  getFavouriteCount,
};
