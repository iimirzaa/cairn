function normalizeSpaces(value) {
  return String(value).normalize('NFKC').trim().replace(/\s+/g, ' ');
}
function normalizeEmail(value) {
  return String(value).trim().toLowerCase();
}
function normalizePhone(value) {
  let digits = String(value).replace(/\D/g, '');
  if (digits.startsWith('00')) digits = digits.slice(2);
  else if (digits.startsWith('0')) digits = `92${digits.slice(1)}`;
  return digits;
}
module.exports = { normalizeSpaces, normalizeEmail, normalizePhone };
