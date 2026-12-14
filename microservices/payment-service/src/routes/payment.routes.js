const express = require("express");

const paymentController = require("../controllers/payment.controller");

const router = express.Router();

// Create a payment
router.post("/", paymentController.createPayment);

// Get payments belonging to an order
router.get("/order/:orderId", paymentController.getOrderPayments);

// Get a payment by ID
router.get("/:id", paymentController.getPayment);

module.exports = router;