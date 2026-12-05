const mongoose = require('mongoose');
const AppError = require('../utils/app-error');
const { normalizePhone, normalizeSpaces, normalizeEmail } = require('../utils/normalize');
const { hashPassword } = require('../utils/password');

function createFleetService({ fleetRepository }) {
  const requiredMethods = [
    'listDrivers', 'findDriverById', 'createDriver', 'updateDriverStatus',
    'listVehicles', 'findVehicleById', 'createVehicle', 'updateVehicleStatus'
  ];
  if (!fleetRepository || requiredMethods.some(name => typeof fleetRepository[name] !== 'function')) {
    throw new TypeError('A valid fleetRepository implementation is required');
  }

  function assertOwner(ownerId) {
    if (!ownerId || !mongoose.isValidObjectId(ownerId)) {
      throw new AppError(401, 'Authenticated owner context is invalid.');
    }
    return new mongoose.Types.ObjectId(ownerId);
  }

  function assertRecordId(id, label) {
    if (!mongoose.isValidObjectId(id)) throw new AppError(400, `Invalid ${label} identifier.`);
    return id;
  }

  function publicDriver(record) {
    if (!record) return record;
    const output = typeof record.toObject === 'function' ? record.toObject() : { ...record };
    delete output.ownerId;
    delete output.phoneNormalized;
    delete output.passwordHash;
    return output;
  }

  function publicVehicle(record) {
    if (!record) return record;
    const output = typeof record.toObject === 'function' ? record.toObject() : { ...record };
    delete output.ownerId;
    delete output.registrationNormalized;
    return output;
  }

  async function listDrivers(ownerId, options = {}) {
    const owner = assertOwner(ownerId);
    const includeArchived = options.includeArchived !== false;
    const records = await fleetRepository.listDrivers(owner, { includeArchived });
    return records.map(publicDriver);
  }

  async function getDriver(ownerId, driverId) {
    const owner = assertOwner(ownerId);
    const id = assertRecordId(driverId, 'driver');
    const record = await fleetRepository.findDriverById(owner, id);
    if (!record) throw new AppError(404, 'Driver not found.');
    return publicDriver(record);
  }

  async function createDriver(ownerId, input) {
    const owner = assertOwner(ownerId);
    const phone = normalizeSpaces(input.phone);
    const phoneNormalized = normalizePhone(phone);
    const fullName = normalizeSpaces(input.fullName);
    const licenseNumber = normalizeSpaces(input.licenseNumber);
    const email = input.email ? normalizeEmail(input.email) : '';
    // Driver login is outside this sprint. The owner sets an initial password now;
    // only its Argon2id hash is persisted, and it is never returned to the client.
    const passwordHash = await hashPassword(input.password);

    // Ownership is always derived from the authenticated request, never the body.
    const record = await fleetRepository.createDriver({
      ownerId: owner,
      fullName,
      phone,
      phoneNormalized,
      email,
      licenseNumber,
      licenseExpiryDate: input.licenseExpiryDate,
      passwordHash,
      status: input.status || 'active',
      invitationStatus: 'not_requested'
    });
    return publicDriver(record);
  }

  async function updateDriverStatus(ownerId, driverId, status) {
    const owner = assertOwner(ownerId);
    const id = assertRecordId(driverId, 'driver');
    const record = await fleetRepository.updateDriverStatus(owner, id, status);
    if (!record) throw new AppError(404, 'Driver not found.');
    return publicDriver(record);
  }

  async function listVehicles(ownerId) {
    const owner = assertOwner(ownerId);
    const records = await fleetRepository.listVehicles(owner);
    return records.map(publicVehicle);
  }

  async function getVehicle(ownerId, vehicleId) {
    const owner = assertOwner(ownerId);
    const id = assertRecordId(vehicleId, 'vehicle');
    const record = await fleetRepository.findVehicleById(owner, id);
    if (!record) throw new AppError(404, 'Vehicle not found.');
    return publicVehicle(record);
  }

  async function createVehicle(ownerId, input) {
    const owner = assertOwner(ownerId);
    const registrationNumber = normalizeSpaces(input.registrationNumber).toUpperCase();
    const registrationNormalized = registrationNumber.replace(/[^A-Z0-9]/g, '');
    const record = await fleetRepository.createVehicle({
      ownerId: owner,
      registrationNumber,
      registrationNormalized,
      makeAndModel: normalizeSpaces(input.makeAndModel),
      vehicleType: normalizeSpaces(input.vehicleType),
      modelYear: Number(input.modelYear),
      seatingCapacity: Number(input.seatingCapacity),
      currentOdometerKm: Number(input.currentOdometerKm),
      status: input.status || 'available',
      lastServiceDate: input.lastServiceDate || null,
      insuranceExpiryDate: input.insuranceExpiryDate || null
    });
    return publicVehicle(record);
  }

  async function updateVehicleStatus(ownerId, vehicleId, status) {
    const owner = assertOwner(ownerId);
    const id = assertRecordId(vehicleId, 'vehicle');
    const record = await fleetRepository.updateVehicleStatus(owner, id, status);
    if (!record) throw new AppError(404, 'Vehicle not found.');
    return publicVehicle(record);
  }

  return Object.freeze({
    listDrivers, getDriver, createDriver, updateDriverStatus,
    listVehicles, getVehicle, createVehicle, updateVehicleStatus
  });
}

module.exports = { createFleetService };
