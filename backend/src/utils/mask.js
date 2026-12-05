function maskEmail(email = '') {
  const [local, domain] = String(email).split('@');
  if (!local || !domain) return '[masked]';
  return `${local.slice(0, 1)}***@${domain}`;
}
module.exports = { maskEmail };
