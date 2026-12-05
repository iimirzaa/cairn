const { normalizePhone } = require('../utils/normalize');
const { z } = require('zod');
const optionalDate = z.union([z.string().refine(v => !Number.isNaN(Date.parse(v)), 'Enter a valid date.'), z.null()]).optional().transform(v => v ?? null);
const driverCreateSchema = z.object({
  fullName: z.string().trim().min(2).max(80),
  phone: z.string().trim().min(8).max(20).refine(value => /^\+?[\d\s()-]+$/.test(value) && normalizePhone(value).length >= 10 && normalizePhone(value).length <= 15, 'Enter a valid phone number.'),
  email: z.string().trim().email().max(254).optional().or(z.literal('')),
  licenseNumber: z.string().trim().min(2).max(40),
  licenseExpiryDate: z.string().refine(value => !Number.isNaN(Date.parse(value)) && new Date(value) > new Date(), 'Enter a future license expiry date.'),
  password: z.string().min(10, 'Password must be at least 10 characters.').max(128).regex(/^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).+$/, 'Password must include uppercase, lowercase, number, and special character.'),
  status: z.enum(['active', 'inactive', 'archived']).optional().default('active'),
}).strict();
const vehicleCreateSchema = z.object({
  registrationNumber: z.string().trim().min(2).max(20),
  makeAndModel: z.string().trim().min(2).max(100),
  vehicleType: z.string().trim().min(2).max(60),
  modelYear: z.coerce.number().int().min(1950).max(2100),
  seatingCapacity: z.coerce.number().int().min(1).max(200),
  currentOdometerKm: z.coerce.number().int().min(0).max(100000000),
  status: z.enum(['available', 'under_maintenance']).optional().default('available'),
  lastServiceDate: optionalDate,
  insuranceExpiryDate: optionalDate,
}).strict();
const driverStatusSchema = z.object({ status: z.enum(['active', 'inactive', 'archived']) }).strict();
const vehicleStatusSchema = z.object({ status: z.enum(['available', 'under_maintenance']) }).strict();
module.exports = { driverCreateSchema, vehicleCreateSchema, driverStatusSchema, vehicleStatusSchema };
