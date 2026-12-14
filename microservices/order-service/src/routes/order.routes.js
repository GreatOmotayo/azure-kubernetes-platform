const express = require("express");

const orderController = require("../controllers/order.controller");

const router = express.Router();

// Create an order
router.post("/", orderController.createOrder);

// Get all orders for a customer
router.get("/customer/:customerId", orderController.getCustomerOrders);

// Get a single order
router.get("/:id", orderController.getOrder);

// Update order status
router.patch("/:id/status", orderController.updateOrderStatus);

module.exports = router;