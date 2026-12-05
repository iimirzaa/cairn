const { verifyAccessToken } = require('../utils/token');
const OwnerRepository = require('../repositories/owner.repository');
const AppError = require('../utils/app-error');
const ownerRepository = new OwnerRepository();

// Use on protected routes. Token-version comparison invalidates old access
// tokens after refresh rotation, logout, password reset, or account revocation.
module.exports = async function authenticate(req, _res, next) {
  try {
    const header = req.get('authorization') || '';
    if (!header.startsWith('Bearer ')) throw new AppError(401, 'Authentication required.');
    const claims = verifyAccessToken(header.slice(7));
    if (!claims.sub || claims.role !== 'owner' || !Number.isInteger(claims.ver)) throw new AppError(401, 'Invalid access token.');
    const owner = await ownerRepository.findById(claims.sub);
    if (!owner || !owner.emailVerified || owner.tokenVersion !== claims.ver)
      throw new AppError(401, 'Access token is invalid or expired.');
    req.auth = { ownerId: String(owner._id), role: owner.role };
    return next();
  } catch (error) {
    return next(error instanceof AppError ? error : new AppError(401, 'Access token is invalid or expired.'));
  }
};
