const express = require("express");
const errorMiddleware = require("./middleware/error.middleware");
const notFoundMiddleware = require("./middleware/not-found.middleware");
const productRoutes = require("./routes/product.routes");

const app = express();

app.use(express.json());

// Health check
app.get("/healthy/live", (req, res) => {
  res.status(200).json({ status: "alive" });
});

app.get("/healthy/ready", (req, res) => {
  res.status(200).json({ status: "ready" });
});

// Product routes
app.use("/products", productRoutes);

// Handle unknown routes
app.use(notFoundMiddleware);

// Centralized error handling
app.use(errorMiddleware);

module.exports = app;