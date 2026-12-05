const FleetRepository = require('../repositories/fleet.repository');
const { createFleetService } = require('../services/fleet.service');

// Composition happens once at module initialization; controllers remain HTTP adapters.
const fleetService = createFleetService({ fleetRepository: new FleetRepository() });

async function listDrivers(req, res, next) {
  try {
    const data = await fleetService.listDrivers(req.auth.ownerId, {
      includeArchived: req.query.includeArchived !== 'false'
    });
    return res.status(200).json({ data });
  } catch (error) { return next(error); }
}

async function getDriver(req, res, next) {
  try {
    const data = await fleetService.getDriver(req.auth.ownerId, req.params.id);
    return res.status(200).json({ data });
  } catch (error) { return next(error); }
}

async function createDriver(req, res, next) {
  try {
    const result = await fleetService.createDriver(req.auth.ownerId, req.body);
    return res.status(201).json(result);
  } catch (error) { return next(error); }
}

async function updateDriverStatus(req, res, next) {
  try {
    const data = await fleetService.updateDriverStatus(
      req.auth.ownerId, req.params.id, req.body.status
    );
    return res.status(200).json({ data });
  } catch (error) { return next(error); }
}

async function listVehicles(req, res, next) {
  try {

    const data = await fleetService.listVehicles(req.auth.ownerId);
    return res.status(200).json({ data });
  } catch (error) { return next(error); }
}

async function getVehicle(req, res, next) {
  try {
    const data = await fleetService.getVehicle(req.auth.ownerId, req.params.id);
    return res.status(200).json({ data });
  } catch (error) { return next(error); }
}

async function createVehicle(req, res, next) {
  try {
    const data = await fleetService.createVehicle(req.auth.ownerId, req.body);
    return res.status(201).json({ data });
  } catch (error) { return next(error); }
}

async function updateVehicleStatus(req, res, next) {
  try {
    const data = await fleetService.updateVehicleStatus(
      req.auth.ownerId, req.params.id, req.body.status
    );
    return res.status(200).json({ data });
  } catch (error) { return next(error); }
}

module.exports = {
  listDrivers, getDriver, createDriver, updateDriverStatus,
  listVehicles, getVehicle, createVehicle, updateVehicleStatus
};
