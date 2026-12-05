const AppError = require('../utils/app-error');

function createCompanyProfileService({ ownerRepository }) {
  if (!ownerRepository || typeof ownerRepository.getCompanyProfile !== 'function' ||
      typeof ownerRepository.saveCompanyProfile !== 'function') {
    throw new TypeError('A valid ownerRepository is required');
  }

  async function get(ownerId) {
    const owner = await ownerRepository.getCompanyProfile(ownerId);
    if (!owner) throw new AppError(404, 'Owner account was not found.');
    const profile = owner.companyProfile || {};
    return {
      companyName: owner.companyName,
      profileCompleted: Boolean(profile.completedAt),
      profile: profile.completedAt ? profile : null
    };
  }

  async function save(ownerId, input) {
    const owner = await ownerRepository.saveCompanyProfile(ownerId, input);
    if (!owner) throw new AppError(404, 'Owner account was not found.');
    return {
      message: 'Company profile saved successfully.',
      companyName: owner.companyName,
      profileCompleted: true,
      profile: owner.companyProfile
    };
  }

  return Object.freeze({ get, save });
}

module.exports = { createCompanyProfileService };
