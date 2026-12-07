const mongoose = require('mongoose');

const userSchema = new mongoose.Schema(
  {
    name: { type: String, required: true, trim: true },
    dob: { type: Date, required: true },
    email: {
      type: String,
      required: true,
      unique: true,
      lowercase: true,
      trim: true,
    },
    address: { type: String, required: true, trim: true },
    phone: {
      type: String,
      required: true,
      match: [/^\d{10}$/, 'Phone must be exactly 10 digits'],
    },
    gender: {
      type: String,
      required: true,
      enum: ['Male', 'Female', 'Other'],
    },
    occupation: {
      type: String,
      required: true,
      enum: ['Studying', 'Employee'],
    },
    education: {
      college: { type: String, trim: true, default: '' },
      course: { type: String, trim: true, default: '' },
      year: { type: String, trim: true, default: '' },
    },
    employment: {
      experienceYears: { type: Number, default: 0 },
      company: { type: String, trim: true, default: '' },
    },
    passwordHash: { type: String, required: true },
    role: { type: String, default: 'user', enum: ['user'] },
    favourites: [{ type: mongoose.Schema.Types.ObjectId, ref: 'PG' }],
    fcmToken: { type: String, default: '' },
  },
  { timestamps: { createdAt: 'createdAt', updatedAt: 'updatedAt' } }
);

userSchema.methods.toSafeObject = function () {
  const obj = this.toObject();
  delete obj.passwordHash;
  return obj;
};

module.exports = mongoose.model('User', userSchema);
