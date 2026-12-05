const FleetDriver = require('../models/FleetDriver');
const FleetVehicle = require('../models/FleetVehicle');

// Persistence only: all business rules and orchestration live in fleet.service.js.
class FleetRepository {
  listDrivers(ownerId, { includeArchived = true } = {}) {
    const filter = { ownerId };
    if (!includeArchived) filter.status = { $ne: 'archived' };
    return FleetDriver.find(filter).sort({ createdAt: -1 }).lean().exec();
  }

  findDriverById(ownerId, driverId) {
    return FleetDriver.findOne({ _id: driverId, ownerId }).lean().exec();
  }

  createDriver(data) {
    return FleetDriver.create(data);
  }

  updateDriverStatus(ownerId, driverId, status) {
    return FleetDriver.findOneAndUpdate(
      { _id: driverId, ownerId },
      { $set: { status } },
      { new: true, runValidators: true }
    ).lean().exec();
  }

  listVehicles(ownerId) {
    return FleetVehicle.find({ ownerId }).sort({ createdAt: -1 }).lean().exec();
  }

  findVehicleById(ownerId, vehicleId) {
    return FleetVehicle.findOne({ _id: vehicleId, ownerId }).lean().exec();
  }

  createVehicle(data) {
    return FleetVehicle.create(data);
  }

  updateVehicleStatus(ownerId, vehicleId, status) {
    return FleetVehicle.findOneAndUpdate(
      { _id: vehicleId, ownerId },
      { $set: { status } },
      { new: true, runValidators: true }
    ).lean().exec();
  }
}

module.exports = FleetRepository;
