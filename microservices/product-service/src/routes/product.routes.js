const express = require("express");

const productController = require("../controllers/product.controller");

const router = express.Router();

// GET /products
router.get("/", productController.getAllProducts);

// GET /products/:id
router.get("/:id", productController.getProductById);

// POST /products
router.post("/", productController.createProduct);

// PUT /products/:id
router.put("/:id", productController.updateProduct);

// DELETE /products/:id
router.delete("/:id", productController.deleteProduct);

// Test routes for error simulation
router.get("/simulate/error500", productController.testError500);

router.get("/simulate/error503", productController.testError503);

// Test route for latency simulation
router.get("/simulate/latency", productController.simulateLatency);

module.exports = router;