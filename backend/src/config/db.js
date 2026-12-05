const mongoose = require('mongoose');
const env = require('./env');
const logger = require('./logger');

mongoose.set('strictQuery', true);
mongoose.set('sanitizeFilter', true);

mongoose.connection.on('disconnected', () => logger.warn('MongoDB disconnected', { event: 'db.disconnected' }));
mongoose.connection.on('reconnected', () => logger.info('MongoDB reconnected', { event: 'db.reconnected' }));
mongoose.connection.on('error', err => logger.error('MongoDB connection error', { event: 'db.error', errorName: err.name }));

async function connectDB() {
  await mongoose.connect(env.MONGO_URI, {
    serverSelectionTimeoutMS: 5000,
    socketTimeoutMS: 45000,
    maxPoolSize: 10,
    minPoolSize: 1,
    autoIndex: env.NODE_ENV !== 'production'
  });
  logger.info('MongoDB connected', { event: 'db.connected' });
}
module.exports = connectDB;
