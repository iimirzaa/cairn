const mongoose = require('mongoose');
const schema = new mongoose.Schema({
  ownerId: { type: mongoose.Schema.Types.ObjectId, ref: 'Owner', required: true, index: true },
  registrationNumber: { type: String, required: true, trim: true, uppercase: true, maxlength: 20 },
  registrationNormalized: { type: String, required: true, trim: true, uppercase: true },
  makeAndModel: { type: String, required: true, trim: true, maxlength: 100 },
  vehicleType: { type: String, required: true, trim: true, maxlength: 60 },
  modelYear: { type: Number, required: true, min: 1950, max: 2100 },
  seatingCapacity: { type: Number, required: true, min: 1, max: 200 },
  currentOdometerKm: { type: Number, required: true, min: 0, max: 100000000 },
  status: { type: String, enum: ['available', 'under_maintenance'], default: 'available' },
  lastServiceDate: { type: Date, default: null },
  insuranceExpiryDate: { type: Date, default: null },
}, { timestamps: true, strict: 'throw', versionKey: false });
schema.index({ ownerId: 1, registrationNormalized: 1 }, { unique: true, name: 'uniq_vehicle_owner_registration' });
module.exports = mongoose.model('FleetVehicle', schema);
