const winston = require('winston');
const env = require('./env');

const SENSITIVE = new Set([
  'password', 'passwordhash', 'token', 'accesstoken', 'refreshtoken',
  'authorization', 'cookie', 'set-cookie', 'secret', 'jwt', 'otp',
  'otpcode', 'otpsecret', 'emailverificationtoken'
]);

function redact(value, depth = 0) {
  if (depth > 8 || value === null || typeof value !== 'object') return value;
  if (Array.isArray(value)) return value.map(v => redact(v, depth + 1));
  const result = {};
  for (const [key, item] of Object.entries(value)) {
    result[key] = SENSITIVE.has(key.toLowerCase()) ? '[REDACTED]' : redact(item, depth + 1);
  }
  return result;
}

const redactFormat = winston.format(info => {
  const clean = redact(info);
  for (const key of Object.keys(info)) delete info[key];
  Object.assign(info, clean);
  return info;
});

const logger = winston.createLogger({
  level: env.LOG_LEVEL,
  silent: env.NODE_ENV === 'test',
  format: winston.format.combine(
    winston.format.errors({ stack: true }),
    redactFormat(),
    winston.format.timestamp(),
    env.NODE_ENV === 'production' ? winston.format.json() : winston.format.printf(({ timestamp, level, message, ...meta }) =>
      `${timestamp} ${level}: ${message}${Object.keys(meta).length ? ` ${JSON.stringify(meta)}` : ''}`)
  ),
  transports: [new winston.transports.Console()]
});
module.exports = logger;
