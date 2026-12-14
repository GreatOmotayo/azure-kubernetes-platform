
const express = require("express");

const cartRoutes = require("./routes/cart.routes");

const notFoundMiddleware = require("./middleware/not-found.middleware");
const errorMiddleware = require("./middleware/error.middleware");

const app = express();

app.use(express.json());

app.get("/healthy/live", (req, res) => {
  res.status(200).json({ status: "alive" });
});

app.get("/healthy/ready", (req, res) => {
  res.status(200).json({ status: "ready" });
});

app.use("/carts", cartRoutes);

app.use(notFoundMiddleware);
app.use(errorMiddleware);

module.exports = app;
