
const express = require("express");

const cartController = require("../controllers/cart.controller");

const router = express.Router();

// Create a cart
router.post("/", cartController.createCart);

// Retrieve a cart
router.get("/:id", cartController.getCart);

// Add a product to a cart
router.post("/:id/items", cartController.addItem);

// Remove a product from a cart
router.delete("/:id/items/:productId", cartController.removeItem);

module.exports = router;
