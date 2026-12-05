module.exports = function validate(schema) {
  return (req, res, next) => {
    const result = schema.safeParse(req.body);
    if (!result.success) {
      const errors = {};
      for (const issue of result.error.issues) {
        const field = issue.path[0];
        if (field && !errors[field]) errors[field] = issue.message;
      }
      req.log.warn('Request validation failed', {
        event: 'validation.failed',
        path: req.path,
        fields: Object.keys(errors)
      });
      return res.status(422).json({ message: 'Validation failed', errors, requestId: req.id });
    }
    req.body = result.data;
    return next();
  };
};
