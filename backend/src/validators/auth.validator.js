const { z } = require('zod');

const email = z.string().trim().email().max(254);
const password = z.string().min(12, 'Password must contain at least 12 characters').max(128);
const ownerSignupSchema = z.object({
  fullName: z.string().trim().min(2).max(60).regex(/^[\p{L} .'-]+$/u, 'Name contains invalid characters'),
  companyName: z.string().trim().min(2).max(80),
  email, phone: z.string().trim().regex(/^\+?[\d\s()-]{10,20}$/, 'Enter a valid phone number'),
  password
}).strict();
const loginSchema = z.object({ email, password: z.string().min(1).max(128) }).strict();
const forgotPasswordSchema = z.object({ email }).strict();
const resendOtpSchema = z.object({ email }).strict();
const verifyOtpSchema = z.object({
  email, otp: z.string().regex(/^\d{6}$/),
  purpose: z.enum(['signup', 'login', 'password_reset'])
}).strict();
const resetPasswordSchema = z.object({
  passwordResetToken: z.string().min(20).max(4096),
  newPassword: password
}).strict();
const refreshSchema = z.object({ refreshToken: z.string().min(60).max(512) }).strict();
module.exports = { ownerSignupSchema, loginSchema, forgotPasswordSchema, resendOtpSchema,
  verifyOtpSchema, resetPasswordSchema, refreshSchema };
