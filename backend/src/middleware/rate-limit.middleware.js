const rateLimit = require('express-rate-limit');
function createLimiter({ windowMs, limit, event }) {
  return rateLimit({
    windowMs, limit, standardHeaders: 'draft-7', legacyHeaders: false,
    handler(req, res) {
      req.log.warn('Rate limit exceeded', { event, path: req.path });
      res.status(429).json({ message: 'Too many requests. Please try again later.', requestId: req.id });
    }
  });
}
const apiLimiter = createLimiter({ windowMs: 15 * 60 * 1000, limit: 300, event: 'rate_limit.api' });
const signupLimiter = createLimiter({ windowMs: 60 * 60 * 1000, limit: 5, event: 'rate_limit.signup' });
const authLimiter = createLimiter({ windowMs: 15 * 60 * 1000, limit: 10, event: 'rate_limit.auth' });
const otpLimiter = createLimiter({ windowMs: 15 * 60 * 1000, limit: 8, event: 'rate_limit.otp' });
module.exports = { apiLimiter, signupLimiter, authLimiter, otpLimiter };
