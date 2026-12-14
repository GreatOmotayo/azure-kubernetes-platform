const express = require("express");
const paymentRoutes = require("./routes/payment.routes");

const app = express();

app.use(express.json());

app.get("/healthy/live", (req, res) => {
  res.status(200).json({ status: "alive" });
});

app.get("/healthy/ready", (req, res) => {
  res.status(200).json({ status: "ready" });
});

app.use("/payments", paymentRoutes);

module.exports = app;