const dotenv = require('dotenv');
const { z } = require('zod');
dotenv.config();

const schema = z.object({
  NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
  PORT: z.coerce.number().int().min(1).max(65535).default(5000),
  MONGO_URI: z.string().min(1),
  JWT_SECRET: z.string().min(32),
  OTP_SECRET: z.string().min(32),
  JWT_ISSUER: z.string().min(1).default('owner-api'),
  JWT_AUDIENCE: z.string().min(1).default('owner-client'),
  JWT_EXPIRES_IN: z.string().default('15m'),
  REFRESH_TOKEN_DAYS: z.coerce.number().int().min(1).max(90).default(30),
  OTP_TTL_MINUTES: z.coerce.number().int().min(3).max(15).default(5),
  OTP_RESEND_SECONDS: z.coerce.number().int().min(30).max(300).default(60),
  OTP_MAX_ATTEMPTS: z.coerce.number().int().min(3).max(10).default(5),
  SMTP_HOST: z.string().optional(),
  SMTP_PORT: z.coerce.number().int().min(1).max(65535).default(587),
  SMTP_SECURE: z.string().default('false'),
  SMTP_USER: z.string().optional(),
  SMTP_PASS: z.string().optional(),
  SMTP_FROM: z.string().email().optional(),
  CORS_ORIGINS: z.string().default('http://localhost:3000'),
  TRUST_PROXY_HOPS: z.coerce.number().int().min(0).max(5).default(0),
  LOG_LEVEL: z.enum(['error', 'warn', 'info', 'http', 'debug']).default('info')
}).superRefine((v, ctx) => {
  if (v.NODE_ENV === 'production') {
    if (v.CORS_ORIGINS.split(',').some(x => !x.trim() || x.trim() === '*'))
      ctx.addIssue({ code: 'custom', path: ['CORS_ORIGINS'], message: 'Production CORS origins must be explicit.' });
    if (!v.SMTP_HOST || !v.SMTP_USER || !v.SMTP_PASS || !v.SMTP_FROM)
      ctx.addIssue({ code: 'custom', path: ['SMTP_HOST'], message: 'SMTP settings are required in production.' });
    if (v.JWT_SECRET.toLowerCase().includes('replace_with') || v.OTP_SECRET.toLowerCase().includes('replace_with'))
      ctx.addIssue({ code: 'custom', path: ['JWT_SECRET'], message: 'Set strong production secrets.' });
  }
});
const parsed = schema.safeParse(process.env);
if (!parsed.success) {
  console.error('Invalid environment configuration:', parsed.error.issues.map(i => `${i.path.join('.')}: ${i.message}`).join('; '));
  process.exit(1);
}
const env = parsed.data;
env.CORS_ORIGIN_LIST = env.CORS_ORIGINS.split(',').map(x => x.trim()).filter(Boolean);
env.SMTP_SECURE = env.SMTP_SECURE === 'true';
module.exports = env;
