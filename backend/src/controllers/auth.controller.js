const { createAuthService } = require('../services/auth.service');
const OwnerRepository = require('../repositories/owner.repository');
const { maskEmail } = require('../utils/mask');
const authService = createAuthService({ ownerRepository: new OwnerRepository() });

async function signupOwner(req, res, next) {
  try {
    const { owner, isRetry } = await authService.registerOwner(req.body);
    req.log.info('Registration OTP issued', { event: isRetry ? 'auth.signup.retry' : 'auth.signup.pending',
      ownerId: owner.id, email: maskEmail(owner.email) });
    return res.status(202).json({
      message: 'Registration is pending email verification. A code has been sent to your email.',
      registrationStatus: 'pending_verification', retry: isRetry,
      user: { id: owner.id, fullName: owner.fullName, companyName: owner.companyName,
        email: owner.email, phone: owner.phone, emailVerified: false }
    });
  } catch (error) {
    // Do not disclose whether an email is already registered.
    if (error.statusCode === 409 && error.details?.email) {
      return res.status(202).json({
        message: 'If this address is eligible for registration, verification instructions will be sent.'
      });
    }
    return next(error);
  }
}
async function resendSignupOtp(req, res, next) {
  try { return res.status(202).json(await authService.resendSignupOtp(req.body)); }
  catch (error) { return next(error); }
}
async function login(req, res, next) {
  try { return res.status(202).json(await authService.login(req.body)); }
  catch (error) { return next(error); }
}
async function verifyOtp(req, res, next) {
  try { return res.status(200).json(await authService.verifyOtp(req.body)); }
  catch (error) { return next(error); }
}
async function forgotPassword(req, res, next) {
  try {
    // Service intentionally returns identical output for known and unknown addresses.
    return res.status(202).json(await authService.forgotPassword(req.body));
  } catch (error) {
    // Do not leak whether an account exists through different responses.
    req.log.warn('Password reset request could not be processed', { event: 'auth.password_reset.request_failed' });
    return res.status(202).json({ message: 'If an eligible account exists, a verification code has been sent.' });
  }
}
async function resetPassword(req, res, next) {
  try { return res.status(200).json(await authService.resetPassword(req.body)); }
  catch (error) { return next(error); }
}
async function refresh(req, res, next) {
   console.log(req.body);
  try { return res.status(200).json(await authService.refreshSession(req.body)); }
  catch (error) { return next(error); }
}
async function logout(req, res, next) {
  try { return res.status(200).json(await authService.logout(req.body)); }
  catch (error) { return next(error); }
}
module.exports = { signupOwner, resendSignupOtp, login, verifyOtp, forgotPassword, resetPassword, refresh, logout };
