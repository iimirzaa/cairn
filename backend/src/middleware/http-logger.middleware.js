const morgan = require('morgan');
const logger = require('../config/logger');

morgan.token('id', (req) => req.id);

module.exports = morgan(
  ':id :remote-addr :method :url :status :res[content-length] - :response-time ms',
  {
    stream: { write: (message) => logger.http(message.trim()) },
    skip: (req) => req.url === '/api/health',
  }
);