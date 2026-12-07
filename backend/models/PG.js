const mongoose = require('mongoose');

const reviewSchema = new mongoose.Schema(
  {
    user: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    userName: { type: String, required: true, trim: true },
    rating: { type: Number, required: true, min: 1, max: 5 },
    comment: { type: String, trim: true, default: '' },
  },
  { timestamps: { createdAt: 'createdAt', updatedAt: false } }
);

const pgSchema = new mongoose.Schema(
  {
    owner: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Owner',
      required: true,
    },
    name: { type: String, required: true, trim: true },
    contact: {
      type: String,
      required: true,
      match: [/^\d{10}$/, 'Contact must be exactly 10 digits'],
    },
    email: {
      type: String,
      required: true,
      lowercase: true,
      trim: true,
    },
    address: { type: String, required: true, trim: true },
    location: {
      type: {
        type: String,
        enum: ['Point'],
        required: true,
        default: 'Point',
      },
      coordinates: {
        type: [Number], // [lng, lat]
        required: true,
        validate: {
          validator: (coords) =>
            Array.isArray(coords) &&
            coords.length === 2 &&
            coords[0] >= -180 &&
            coords[0] <= 180 &&
            coords[1] >= -90 &&
            coords[1] <= 90,
          message: 'Coordinates must be [longitude, latitude]',
        },
      },
    },
    rentMin: { type: Number, required: true, min: 0 },
    rentMax: { type: Number, required: true, min: 0 },
    genderType: {
      type: String,
      required: true,
      enum: ['Boys', 'Girls', 'Unisex'],
    },
    sharing: {
      type: [Number],
      required: true,
      validate: {
        validator: (arr) => Array.isArray(arr) && arr.length > 0,
        message: 'At least one sharing option is required',
      },
    },
    roomType: {
      type: String,
      required: true,
      enum: ['AC', 'Non-AC', 'Both'],
    },
    food: {
      type: String,
      required: true,
      enum: ['With', 'Without'],
    },
    features: { type: [String], default: [] },
    photos: { type: [String], default: [] },
    favouriteCount: { type: Number, default: 0, min: 0 },
    isPgOfTheWeek: { type: Boolean, default: false },
    reviews: { type: [reviewSchema], default: [] },
    averageRating: { type: Number, default: 0 },
    reviewCount: { type: Number, default: 0 },
  },
  { timestamps: { createdAt: 'createdAt', updatedAt: 'updatedAt' } }
);

pgSchema.index({ location: '2dsphere' });
pgSchema.index({ name: 'text', address: 'text' });

module.exports = mongoose.model('PG', pgSchema);
