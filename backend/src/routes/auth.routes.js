const { Router } = require('express');
const { signupLimiter, authLimiter, otpLimiter } = require('../middleware/rate-limit.middleware');
const validate = require('../middleware/validate.middleware');
const {
  ownerSignupSchema, loginSchema, forgotPasswordSchema, resendOtpSchema, verifyOtpSchema,
  resetPasswordSchema, refreshSchema
} = require('../validators/auth.validator');
const controller = require('../controllers/auth.controller');

const router = Router();
router.post('/owner/signup', signupLimiter, validate(ownerSignupSchema), controller.signupOwner);
router.post('/owner/resend-otp', otpLimiter, validate(resendOtpSchema), controller.resendSignupOtp);
router.post('/owner/login', authLimiter, validate(loginSchema), controller.login);
router.post('/owner/verify-otp', otpLimiter, validate(verifyOtpSchema), controller.verifyOtp);
router.post('/owner/forgot-password', authLimiter, validate(forgotPasswordSchema), controller.forgotPassword);
router.post('/owner/reset-password', authLimiter, validate(resetPasswordSchema), controller.resetPassword);
router.post('/owner/refresh-token', authLimiter, validate(refreshSchema), controller.refresh);
router.post('/owner/logout', authLimiter, validate(refreshSchema), controller.logout);
module.exports = router;
