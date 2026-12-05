const { randomUUID } = require('node:crypto');
const logger = require('../config/logger');

module.exports = function requestId(req, res, next) {
  req.id = randomUUID();
  req.log = logger.child({ requestId: req.id });
  res.setHeader('X-Request-Id', req.id);
  next();
};
