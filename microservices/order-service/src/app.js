const express = require("express");
const orderRoutes = require("./routes/order.routes");

const app = express();

app.use(express.json());

app.get("/healthy/live", (req, res) => {
  res.status(200).json({ status: "alive" });
});

app.get("/healthy/ready", (req, res) => {
  res.status(200).json({ status: "ready" });
});

app.use("/orders", orderRoutes);

module.exports = app;