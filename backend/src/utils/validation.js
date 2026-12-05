import { companyKey, normalizePhone } from './normalize.js';

const MAX_NAME = 30;
const MAX_PASSWORD = 64; // caps hashing cost

const str = (v) => (v ?? '').toString().trim();

export const personName = (v, label = 'Full name') => {
  const value = str(v);
  if (!value) return `${label} is required`;
  if (/\d/.test(value)) return `${label} cannot contain numbers`;
  if (!/^[\p{L} .'-]+$/u.test(value)) return `${label} contains invalid characters`;
  if (value.length > MAX_NAME) return `${label} must be ${MAX_NAME} characters or less`;
  return null;
};

export const companyName = (v, label = 'Company name') => {
  const value = str(v);
  if (!value) return `${label} is required`;
  if (/\d/.test(value)) return `${label} cannot contain numbers`;
  if (!/^[\p{L} .,&'-]+$/u.test(value)) return `${label} contains invalid characters`;
  if (value.length > MAX_NAME) return `${label} must be ${MAX_NAME} characters or less`;
  if (companyKey(value).length < 2) return `${label} is too short`;
  return null;
};

export const email = (v) => {
  const value = str(v);
  if (!value) return 'Email is required';
  if (value.length > 254) return 'Enter a valid email';
  return /^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(value) ? null : 'Enter a valid email';
};

export const phone = (v) => {
  const value = str(v);
  if (!value) return 'Phone number is required';
  if (!/^\+?[\d\s()-]+$/.test(value)) return 'Enter a valid phone number';
  const digits = normalizePhone(value).length;
  return digits >= 10 && digits <= 15 ? null : 'Enter a valid phone number';
};

export const password = (v) => {
  if (typeof v !== 'string' || !v) return 'Password is required';
  if (v.length < 8) return 'Use at least 8 characters';
  if (v.length > MAX_PASSWORD) return `Use at most ${MAX_PASSWORD} characters`;
  if (!/\d/.test(v)) return 'Include at least one number';
  if (!/[^A-Za-z0-9]/.test(v)) return 'Include at least one symbol';
  return null;
};

export const otpCode = (v) => (/^\d{6}$/.test(str(v)) ? null : 'Enter the 6-digit code');