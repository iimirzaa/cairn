const { z } = require('zod');

const text = (min, max) => z.string().trim().min(min).max(max);
const companyProfileSchema = z.object({
  legalName: text(2, 100),
  addressLine1: text(5, 160),
  addressLine2: z.string().trim().max(160).optional().default(''),
  city: text(2, 80),
  state: z.string().trim().max(80).optional().default(''),
  postalCode: z.string().trim().max(20).optional().default(''),
  country: text(2, 80),
  fleetSize: z.coerce.number().int().min(1).max(100000),
  registrationNumber: z.string().trim().max(60).optional().default('')
}).strict();

module.exports = { companyProfileSchema };
