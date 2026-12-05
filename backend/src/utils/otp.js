const { createHmac, randomInt, timingSafeEqual } = require('node:crypto');
const env = require('../config/env');

function generateOtp() {
  return String(randomInt(0, 1_000_000)).padStart(6, '0');
}
function hashOtp(ownerId, purpose, code) {
  return createHmac('sha256', env.OTP_SECRET)
    .update(`${purpose}:${ownerId}:${code}`).digest('hex');
}
function otpMatches(storedHash, ownerId, purpose, code) {
  if (typeof storedHash !== 'string' || !/^[a-f0-9]{64}$/i.test(storedHash)) return false;
  const expected = Buffer.from(storedHash, 'hex');
  const actual = Buffer.from(hashOtp(ownerId, purpose, code), 'hex');
  return expected.length === actual.length && timingSafeEqual(expected, actual);
}
module.exports = { generateOtp, hashOtp, otpMatches };
