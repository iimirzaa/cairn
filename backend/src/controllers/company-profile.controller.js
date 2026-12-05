const OwnerRepository = require('../repositories/owner.repository');
const { createCompanyProfileService } = require('../services/company-profile.service');
const service = createCompanyProfileService({ ownerRepository: new OwnerRepository() });

async function get(req, res, next) {
  try { return res.status(200).json(await service.get(req.auth.ownerId)); }
  catch (error) { return next(error); }
}

async function save(req, res, next) {
  try { return res.status(200).json(await service.save(req.auth.ownerId, req.body)); }
  catch (error) { return next(error); }
}

module.exports = { get, save };
