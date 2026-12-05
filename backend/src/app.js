const express = require('express');
const helmet = require('helmet');
const cors = require('cors');
const compression = require('compression');
const morgan = require('morgan');
const env = require('./config/env');
const logger = require('./config/logger');
const requestId = require('./middleware/request-id.middleware');
const { apiLimiter } = require('./middleware/rate-limit.middleware');
const authRoutes = require('./routes/auth.routes');
const ownerRoutes = require('./routes/owner.routes');
const fleetRoutes = require('./routes/fleet.routes');
const notFound = require('./middleware/not-found.middleware');
const errorHandler = require('./middleware/error.middleware');
const mongoose = require('mongoose');

const app = express();
app.disable('x-powered-by');
if (env.TRUST_PROXY_HOPS > 0) app.set('trust proxy', env.TRUST_PROXY_HOPS);

app.use(requestId);
app.use(helmet({
  contentSecurityPolicy: {
    directives: {
      defaultSrc: ["'none'"],
      frameAncestors: ["'none'"],
      formAction: ["'none'"],
      baseUri: ["'none'"]
    }
  },
  crossOriginEmbedderPolicy: false
}));
app.use(cors({
  origin(origin, callback) {
    // No Origin is normal for mobile/server-to-server clients. Browser origins are allowlisted.
    if (!origin || env.CORS_ORIGIN_LIST.includes(origin)) return callback(null, true);
    return callback(new Error('Origin not allowed by CORS'));
  },
  methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization', 'X-Request-Id'],
  credentials: false,
  maxAge: 600
}));
app.use(compression());
app.use(express.json({ limit: '10kb', strict: true }));
app.use(express.urlencoded({ extended: false, limit: '10kb', parameterLimit: 20 }));
if (env.NODE_ENV !== 'test') {
  morgan.token('id', req => req.id);
  morgan('":method :url :status :response-time ms" :id', {
    stream: { write: line => logger.http(line.trim()) }
  });
}
app.use(['/api', '/cairn/api'], apiLimiter);

app.get('/api/health/live', (_req, res) => res.status(200).json({ status: 'ok' }));
app.get('/api/health/ready', (_req, res) => {
  const ready = mongoose.connection.readyState === 1;
  return res.status(ready ? 200 : 503).json({ status: ready ? 'ready' : 'not_ready' });
});
app.use('/cairn/api/auth', authRoutes);
app.use('/cairn/api/owner', ownerRoutes);
app.use('/cairn/api/owner', fleetRoutes);

app.use(notFound);
app.use(errorHandler);
module.exports = app;
