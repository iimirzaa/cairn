const http = require('node:http');
const mongoose = require('mongoose');
const env = require('./config/env');
const logger = require('./config/logger');
const connectDB = require('./config/db');
const app = require('./app');

async function start() {
  await connectDB();
  const server = http.createServer(app);
  server.requestTimeout = 15000;
  server.headersTimeout = 16000;
  server.keepAliveTimeout = 5000;

  await new Promise((resolve, reject) => {
    server.once('error', reject);
    server.listen(env.PORT, resolve);
  });
  logger.info('API server started', { event: 'server.started', port: env.PORT, environment: env.NODE_ENV });

  let shuttingDown = false;
  async function shutdown(signal) {
    if (shuttingDown) return;
    shuttingDown = true;
    logger.info('Graceful shutdown started', { event: 'server.shutdown', signal });
    const forceExit = setTimeout(() => {
      logger.error('Graceful shutdown timed out', { event: 'server.shutdown_timeout' });
      process.exit(1);
    }, 10000);
    forceExit.unref();

    server.close(async error => {
      try {
        await mongoose.disconnect();
        clearTimeout(forceExit);
        if (error) throw error;
        process.exit(0);
      } catch (err) {
        logger.error('Shutdown failed', { event: 'server.shutdown_failed', errorName: err.name });
        process.exit(1);
      }
    });
  }

  process.once('SIGINT', () => shutdown('SIGINT'));
  process.once('SIGTERM', () => shutdown('SIGTERM'));
  server.on('error', err => logger.error('HTTP server error', { event: 'server.error', errorName: err.name }));
}

process.on('unhandledRejection', reason => {
  logger.error('Unhandled promise rejection', { event: 'process.unhandled_rejection', reason: String(reason) });
  process.exit(1);
});
process.on('uncaughtException', error => {
  logger.error('Uncaught exception', { event: 'process.uncaught_exception', errorName: error.name, stack: error.stack });
  process.exit(1);
});

start().catch(error => {
  logger.error('Server startup failed', { event: 'server.start_failed', errorName: error.name, stack: error.stack });
  process.exit(1);
});
