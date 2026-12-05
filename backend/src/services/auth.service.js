const { randomBytes, createHash } = require('node:crypto');
const jwt = require('jsonwebtoken');
const AppError = require('../utils/app-error');
const env = require('../config/env');
const { hashPassword, verifyPassword } = require('../utils/password');
const { normalizeEmail, normalizeSpaces, normalizePhone } = require('../utils/normalize');
const { generateOtp, hashOtp, otpMatches } = require('../utils/otp');
const { signAccessToken, createRefreshToken, hashRefreshToken, safeHashEqual } = require('../utils/token');
const { sendOtpEmail } = require('./email.service');

const GENERIC_OTP_ERROR = 'The verification code is invalid or expired.';
const INVALID_LOGIN = 'Invalid email or password.';
function normalizeCompanyName(value) { return normalizeSpaces(value).normalize('NFKC').toLowerCase(); }
function duplicateConflict(field, message) { return new AppError(409, message, { [field]: message }); }

function createAuthService({ ownerRepository, emailService = { sendOtpEmail } }) {
  const required = ['findByEmail','findByCompanyName','create','updateUnverified','saveOtp','clearOtp',
    'consumeOtp','incrementOtpAttempts','updatePasswordAndRevoke','findById','activateVerifiedAccount',
    'setInitialRefreshToken','incrementTokenVersion','rotateRefreshToken','revokeRefreshToken'];
  if (!ownerRepository || required.some(k => typeof ownerRepository[k] !== 'function')) {
    throw new TypeError('A valid ownerRepository implementation is required');
  }

  const refreshExpiry = () => new Date(Date.now() + env.REFRESH_TOKEN_DAYS * 86400000);
  const publicUser = owner => ({
    id: String(owner._id || owner.id), fullName: owner.fullName, companyName: owner.companyName,
    email: owner.email, phone: owner.phone, emailVerified: owner.emailVerified
  });
  async function issueOtp(owner, purpose) {
    const now = Date.now();
    if (owner.otpLastSentAt && now - new Date(owner.otpLastSentAt).getTime() < env.OTP_RESEND_SECONDS * 1000) {
      throw new AppError(429, 'Please wait before requesting another verification code.');
    }
    const code = generateOtp();
    const challenge = {
      otpPurpose: purpose, otpHash: hashOtp(owner._id, purpose, code),
      otpExpiresAt: new Date(now + env.OTP_TTL_MINUTES * 60000),
      otpAttempts: 0, otpLastSentAt: new Date(now), otpLockedUntil: null
    };
    const savedChallenge = await ownerRepository.saveOtp(
      owner._id, challenge, new Date(now - env.OTP_RESEND_SECONDS * 1000)
    );
    if (!savedChallenge) throw new AppError(429, 'Please wait before requesting another verification code.');
    // Never log or return OTP. If SMTP fails, clear challenge so it cannot be guessed.
    try {
      await emailService.sendOtpEmail(owner.email, code, purpose, env.OTP_TTL_MINUTES);
    } catch (error) {
      await ownerRepository.clearOtp(owner._id).catch(() => {});
      throw new AppError(503, 'Unable to send verification email. Please try again later.');
    }
    return true;
  }
  async function registerOwner(input) {
    const email = normalizeEmail(input.email);
    const fullName = normalizeSpaces(input.fullName);
    const companyName = normalizeSpaces(input.companyName);
    const companyNameNormalized = normalizeCompanyName(companyName);
    const phone = normalizePhone(input.phone);
    const existing = await ownerRepository.findByEmail(email);
    if (existing?.otpLastSentAt && Date.now() - new Date(existing.otpLastSentAt).getTime() < env.OTP_RESEND_SECONDS * 1000) {
      throw new AppError(429, 'Please wait before requesting another verification code.');
    }
    if (existing?.emailVerified) throw duplicateConflict('email', 'An account with this email already exists');
    const company = await ownerRepository.findByCompanyName(companyNameNormalized);
    if (company && String(company._id) !== String(existing?._id))
      throw duplicateConflict('companyName', 'This company name is already in use');
    const passwordHash = await hashPassword(input.password);
    const data = { fullName, companyName, companyNameNormalized, email, phone, passwordHash };
    let owner;
    try {
      owner = existing ? await ownerRepository.updateUnverified(existing._id, data) : await ownerRepository.create(data);
      if (!owner) throw duplicateConflict('email', 'This account has already been verified. Please sign in.');
    } catch (error) {
      if (error.code === 11000) throw duplicateConflict('email', 'An account with this email or company already exists');
      throw error;
    }
    await issueOtp(owner, 'signup');
    return { owner, isRetry: Boolean(existing) };
  }
  async function resendSignupOtp(input) {
    const owner = await ownerRepository.findByEmail(normalizeEmail(input.email));
    if (owner && !owner.emailVerified) {
      await issueOtp(owner, 'signup');
    }
    // Do not reveal whether the email is registered or pending verification.
    return { message: 'If the account is eligible, a verification code has been sent.' };
  }

  async function login(input) {
    const owner = await ownerRepository.findByEmail(normalizeEmail(input.email));
    // Perform comparable password-hash work for unknown addresses to reduce timing-based enumeration.
    const passwordValid = owner
      ? await verifyPassword(owner.passwordHash, input.password)
      : (await hashPassword(input.password), false);
    if (!owner || !owner.emailVerified || !passwordValid) throw new AppError(401, INVALID_LOGIN);
    await issueOtp(owner, 'login');
    return { message: 'A verification code has been sent to your email.', challenge: 'login' };
  }
  async function verifyOtp(input) {
    const email = normalizeEmail(input.email);
    const purpose = input.purpose;
    const owner = await ownerRepository.findByEmail(email);
    const allowed = owner && owner.otpPurpose === purpose &&
      owner.otpExpiresAt && new Date(owner.otpExpiresAt).getTime() > Date.now() &&
      (!owner.otpLockedUntil || new Date(owner.otpLockedUntil).getTime() <= Date.now());
    if (!allowed) throw new AppError(400, GENERIC_OTP_ERROR);
    if (!otpMatches(owner.otpHash, owner._id, purpose, input.otp)) {
      await ownerRepository.incrementOtpAttempts(
        owner._id, purpose, owner.otpHash, env.OTP_MAX_ATTEMPTS, new Date(Date.now() + 15 * 60000)
      );
      throw new AppError(400, GENERIC_OTP_ERROR);
    }
    const consumed = await ownerRepository.consumeOtp(owner._id, purpose, owner.otpHash, new Date(), env.OTP_MAX_ATTEMPTS);
    if (!consumed) throw new AppError(400, GENERIC_OTP_ERROR);
    if (purpose === 'password_reset') {
      const resetToken = jwt.sign({ purpose: 'password_reset', ver: consumed.tokenVersion || 0 },
        env.JWT_SECRET, { algorithm: 'HS256', subject: String(consumed._id),
          issuer: env.JWT_ISSUER, audience: env.JWT_AUDIENCE, expiresIn: '10m' });
      return { purpose, passwordResetToken: resetToken };
    }
    let activeOwner = consumed;
    if (purpose === 'signup') {
      activeOwner = await ownerRepository.activateVerifiedAccount(consumed._id);
      if (!activeOwner) throw new AppError(409, 'Account verification could not be completed. Please retry.');
    }
    if (!activeOwner.emailVerified) throw new AppError(403, 'Email verification is required.');
    return { purpose, user: publicUser(activeOwner), ...(await createSession(activeOwner)) };
  }
  async function createSession(owner) {
    // A new login invalidates every older access/refresh token for this account.
    const sessionOwner = await ownerRepository.incrementTokenVersion(owner._id);
    if (!sessionOwner) throw new AppError(503, 'Unable to create a session. Please try again.');
    const refresh = createRefreshToken(sessionOwner._id, sessionOwner.tokenVersion);
    const saved = await ownerRepository.setInitialRefreshToken(sessionOwner._id, sessionOwner.tokenVersion, refresh.hash, refreshExpiry());
    if (!saved) throw new AppError(503, 'Unable to create a session. Please try again.');
    return { accessToken: signAccessToken(sessionOwner), refreshToken: refresh.token, tokenType: 'Bearer',
      expiresIn: env.JWT_EXPIRES_IN };
  }
  async function forgotPassword(input) {
    const owner = await ownerRepository.findByEmail(normalizeEmail(input.email));
    if (owner?.emailVerified) await issueOtp(owner, 'password_reset');
    // Same response for known and unknown addresses.
    return { message: 'If an eligible account exists, a verification code has been sent.' };
  }
  async function resetPassword(input) {
    let claims;
    try {
      claims = jwt.verify(input.passwordResetToken, env.JWT_SECRET, {
        algorithms: ['HS256'], issuer: env.JWT_ISSUER, audience: env.JWT_AUDIENCE
      });
    } catch { throw new AppError(400, 'Password reset session is invalid or expired.'); }
    if (claims.purpose !== 'password_reset' || !claims.sub) throw new AppError(400, 'Password reset session is invalid or expired.');
    // Resolve account by id and verify token version before changing credentials.
    const target = await ownerRepository.findById(claims.sub);
    if (!target || !target.emailVerified || target.tokenVersion !== claims.ver)
      throw new AppError(400, 'Password reset session is invalid or expired.');
    const passwordHash = await hashPassword(input.newPassword);
    const updated = await ownerRepository.updatePasswordAndRevoke(target._id, claims.ver, passwordHash);
    if (!updated) throw new AppError(400, 'Password reset session is invalid or expired.');
    return { message: 'Password has been reset. Please log in.' };
  }
  async function refreshSession(input) {
    const parts = String(input.refreshToken || '').split('.');
    if (parts.length !== 3 || !/^[a-f0-9]{24}$/i.test(parts[0]) || !/^\d+$/.test(parts[1]))
      throw new AppError(401, 'Refresh token is invalid or expired.');
    const [ownerId, versionText] = parts;
    const version = Number(versionText);
    const oldHash = hashRefreshToken(input.refreshToken);
    const owner = await ownerRepository.findById(ownerId);
    if (!owner || !owner.emailVerified || owner.tokenVersion !== version ||
        !safeHashEqual(owner.refreshTokenHash, oldHash) ||
        !owner.refreshTokenExpiresAt || new Date(owner.refreshTokenExpiresAt) <= new Date())
      throw new AppError(401, 'Refresh token is invalid or expired.');
    const nextVersion = version + 1;
    const next = createRefreshToken(ownerId, nextVersion);
    const rotated = await ownerRepository.rotateRefreshToken(ownerId, version, oldHash, next.hash, refreshExpiry());
    if (!rotated) throw new AppError(401, 'Refresh token is invalid or expired.');
    return { accessToken: signAccessToken(rotated), refreshToken: next.token,
      tokenType: 'Bearer', expiresIn: env.JWT_EXPIRES_IN };
  }
  async function logout(input) {
    const parts = String(input.refreshToken || '').split('.');
    if (parts.length === 3 && /^\d+$/.test(parts[1])) {
      await ownerRepository.revokeRefreshToken(parts[0], Number(parts[1]), hashRefreshToken(input.refreshToken));
    }
    return { message: 'Logged out.' };
  }
  return Object.freeze({ registerOwner, resendSignupOtp, login, verifyOtp, forgotPassword, resetPassword, refreshSession, logout });
}
module.exports = { createAuthService };
