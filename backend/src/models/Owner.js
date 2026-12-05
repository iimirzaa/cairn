const mongoose = require('mongoose');

const ownerSchema = new mongoose.Schema({
  fullName: { type: String, required: true, trim: true, maxlength: 60 },
  companyName: { type: String, required: true, trim: true, maxlength: 80 },
  companyNameNormalized: { type: String, required: true, select: false },
  email: { type: String, required: true, lowercase: true, trim: true, maxlength: 254 },
  phone: { type: String, required: true, trim: true, maxlength: 16 },
  passwordHash: { type: String, required: true, select: false },
  emailVerified: { type: Boolean, required: true, default: false },
  emailVerifiedAt: { type: Date, default: null },
  role: { type: String, enum: ['owner'], default: 'owner', immutable: true },

  // A single active, purpose-bound OTP challenge per account.
  otpPurpose: { type: String, enum: ['signup', 'login', 'password_reset', null], default: null, select: false },
  otpHash: { type: String, default: null, select: false },
  otpExpiresAt: { type: Date, default: null, select: false },
  otpAttempts: { type: Number, default: 0, select: false },
  otpLastSentAt: { type: Date, default: null, select: false },
  otpLockedUntil: { type: Date, default: null, select: false },

  // Only a hash of the opaque refresh token is persisted.
  refreshTokenHash: { type: String, default: null, select: false },
  refreshTokenExpiresAt: { type: Date, default: null, select: false },
  companyProfile: {
    legalName: { type: String, trim: true, maxlength: 100 },
    addressLine1: { type: String, trim: true, maxlength: 160 },
    addressLine2: { type: String, trim: true, maxlength: 160, default: '' },
    city: { type: String, trim: true, maxlength: 80 },
    state: { type: String, trim: true, maxlength: 80, default: '' },
    postalCode: { type: String, trim: true, maxlength: 20, default: '' },
    country: { type: String, trim: true, maxlength: 80 },
    fleetSize: { type: Number, min: 1, max: 100000 },
    registrationNumber: { type: String, trim: true, maxlength: 60, default: '' },
    completedAt: { type: Date, default: null }
  },
  tokenVersion: { type: Number, default: 0, min: 0 }
}, {
  timestamps: true,
  strict: 'throw',
  versionKey: false,
  toJSON: { transform(_doc, ret) {
    for (const key of ['passwordHash', 'companyNameNormalized', 'otpPurpose', 'otpHash',
      'otpExpiresAt', 'otpAttempts', 'otpLastSentAt', 'otpLockedUntil',
      'refreshTokenHash', 'refreshTokenExpiresAt']) delete ret[key];
    return ret;
  }}
});

ownerSchema.index({ email: 1 }, { unique: true, name: 'uniq_owner_email' });
ownerSchema.index({ companyNameNormalized: 1 }, { unique: true, name: 'uniq_owner_company_name' });
module.exports = mongoose.model('Owner', ownerSchema);
