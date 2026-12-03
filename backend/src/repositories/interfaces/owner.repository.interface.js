/** Persistence contract. Implementations must preserve atomic security transitions. */
class OwnerRepositoryInterface {
  async findByEmail(_email) { throw new Error('findByEmail() must be implemented'); }
  async findById(_ownerId) { throw new Error('findById() must be implemented'); }
  async findByCompanyName(_normalizedName) { throw new Error('findByCompanyName() must be implemented'); }
  async create(_ownerData) { throw new Error('create() must be implemented'); }
  async updateUnverified(_ownerId, _ownerData) { throw new Error('updateUnverified() must be implemented'); }
  async saveOtp(_ownerId, _challenge, _resendBefore) { throw new Error('saveOtp() must be implemented'); }
  async clearOtp(_ownerId) { throw new Error('clearOtp() must be implemented'); }
  async consumeOtp(_ownerId, _purpose, _expectedHash, _now, _maxAttempts) { throw new Error('consumeOtp() must be implemented'); }
  async incrementOtpAttempts(_ownerId, _purpose, _expectedHash, _maxAttempts, _lockUntil) { throw new Error('incrementOtpAttempts() must be implemented'); }
  async updatePasswordAndRevoke(_ownerId, _expectedVersion, _passwordHash) { throw new Error('updatePasswordAndRevoke() must be implemented'); }
  async activateVerifiedAccount(_ownerId) { throw new Error('activateVerifiedAccount() must be implemented'); }
  async incrementTokenVersion(_ownerId) { throw new Error('incrementTokenVersion() must be implemented'); }
  async setInitialRefreshToken(_ownerId, _version, _hash, _expiresAt) { throw new Error('setInitialRefreshToken() must be implemented'); }
  async rotateRefreshToken(_ownerId, _oldVersion, _oldHash, _newHash, _expiresAt) { throw new Error('rotateRefreshToken() must be implemented'); }
  async revokeRefreshToken(_ownerId, _version, _hash) { throw new Error('revokeRefreshToken() must be implemented'); }
}
module.exports = OwnerRepositoryInterface;
