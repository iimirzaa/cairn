const argon2 = require('argon2');

const OPTIONS = Object.freeze({
  type: argon2.argon2id,
  memoryCost: 19456,
  timeCost: 2,
  parallelism: 1
});

async function hashPassword(password) {
  return argon2.hash(password, OPTIONS);
}
async function verifyPassword(hash, password) {
  try {
    return await argon2.verify(hash, password);
  } catch {
    return false;
  }
}
module.exports = { hashPassword, verifyPassword };
