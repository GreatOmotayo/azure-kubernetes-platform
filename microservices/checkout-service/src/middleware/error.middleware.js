function errorMiddleware(error, req, res, next) {
  console.error({
    message: error.message,
    method: req.method,
    path: req.originalUrl,
  });

  // Known application errors
  if (error.isOperational) {
    return res.status(error.statusCode).json({
      error: {
        code: error.code,
        message: error.message,
      },
    });
  }

  // Invalid JSON request body
  if (
    error instanceof SyntaxError &&
    error.status === 400 &&
    "body" in error
  ) {
    return res.status(400).json({
      error: {
        code: "INVALID_JSON",
        message: "Request body contains invalid JSON",
      },
    });
  }

  // Unexpected errors
  return res.status(500).json({
    error: {
      code: "INTERNAL_SERVER_ERROR",
      message: "An unexpected error occurred",
    },
  });
}

module.exports = errorMiddleware;