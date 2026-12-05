const { Router } = require('express');
const authenticate = require('../middleware/authenticate.middleware');
const validate = require('../middleware/validate.middleware');
const { companyProfileSchema } = require('../validators/company-profile.validator');
const controller = require('../controllers/company-profile.controller');

const router = Router();
router.use(authenticate);
router.get('/company-profile', controller.get);
router.put('/company-profile', validate(companyProfileSchema), controller.save);
module.exports = router;
