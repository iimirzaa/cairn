const logger = require('../config/logger');

module.exports = function errorHandler(err, req, res, _next) {
  const log = req.log || logger;

  if (res.headersSent) return;
  if (err.type === 'entity.parse.failed') {
    return res.status(400).json({ message: 'Invalid JSON body', requestId: req.id });
  }
  if (err.type === 'entity.too.large') {
    return res.status(413).json({ message: 'Request body too large', requestId: req.id });
  }
  if (err.name === 'ValidationError' || err.name === 'CastError') {
    return res.status(400).json({ message: 'Invalid request data', requestId: req.id });
  }
  if (err.code === 11000) {
    return res.status(409).json({ message: 'A record with this value already exists', requestId: req.id });
  }

  const status = Number.isInteger(err.statusCode) && err.statusCode >= 400 && err.statusCode < 500
    ? err.statusCode : 500;

  if (status >= 500) {
    log.error('Unhandled application error', {
      event: 'http.error',
      method: req.method,
      path: req.path,
      errorName: err.name,
      stack: err.stack
    });
  } else {
    log.warn('Request rejected', { event: 'http.rejected', status, path: req.path });
  }

  return res.status(status).json({
    message: status >= 500 ? 'Internal server error' : err.message,
    ...(status < 500 && err.details ? { errors: err.details } : {}),
    requestId: req.id
  });
};
