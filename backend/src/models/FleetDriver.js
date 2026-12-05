const mongoose = require('mongoose');
const schema = new mongoose.Schema({
  ownerId: { type: mongoose.Schema.Types.ObjectId, ref: 'Owner', required: true, index: true },
  fullName: { type: String, required: true, trim: true, minlength: 2, maxlength: 80 },
  phone: { type: String, required: true, trim: true, maxlength: 20 },
  phoneNormalized: { type: String, required: true, trim: true },
  email: { type: String, trim: true, lowercase: true, maxlength: 254, default: '' },
  licenseNumber: { type: String, required: true, trim: true, maxlength: 40 },
  licenseExpiryDate: { type: Date, required: true },
  // Owner sets this initial credential. It is never selected by default or returned by APIs.
  passwordHash: { type: String, required: true, select: false },
  status: { type: String, enum: ['active', 'inactive', 'archived'], default: 'active' },
  invitationStatus: { type: String, enum: ['not_requested', 'pending_provider'], default: 'not_requested' },
}, { timestamps: true, strict: 'throw', versionKey: false });
schema.index({ ownerId: 1, phoneNormalized: 1 }, { unique: true, name: 'uniq_driver_owner_phone' });
schema.index({ ownerId: 1, licenseNumber: 1 }, { unique: true, name: 'uniq_driver_owner_license' });
module.exports = mongoose.model('FleetDriver', schema);
