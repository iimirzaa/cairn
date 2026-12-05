const jwt = require('jsonwebtoken');
const { randomBytes, createHash, timingSafeEqual } = require('node:crypto');
const env = require('../config/env');

function signAccessToken(owner) {
  return jwt.sign({ role: 'owner', ver: owner.tokenVersion || 0 }, env.JWT_SECRET, {
    algorithm: 'HS256', subject: String(owner.id || owner._id),
    issuer: env.JWT_ISSUER, audience: env.JWT_AUDIENCE, expiresIn: env.JWT_EXPIRES_IN
  });
}
function verifyAccessToken(token) {
  return jwt.verify(token, env.JWT_SECRET, {
    algorithms: ['HS256'], issuer: env.JWT_ISSUER, audience: env.JWT_AUDIENCE
  });
}
function createRefreshToken(ownerId, version) {
  const secret = randomBytes(48).toString('base64url');
  const token = `${ownerId}.${version}.${secret}`;
  return { token, hash: hashRefreshToken(token) };
}
function hashRefreshToken(token) {
  return createHash('sha256').update(token).digest('hex');
}
function safeHashEqual(a, b) {
  if (typeof a !== 'string' || typeof b !== 'string' || !/^[a-f0-9]{64}$/i.test(a) || !/^[a-f0-9]{64}$/i.test(b)) return false;
  return timingSafeEqual(Buffer.from(a, 'hex'), Buffer.from(b, 'hex'));
}
module.exports = { signAccessToken, verifyAccessToken, createRefreshToken, hashRefreshToken, safeHashEqual };
