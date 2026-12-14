const express = require("express");

const checkoutController = require("../controllers/checkout.controller");

const router = express.Router();

router.post("/", checkoutController.createCheckout);

module.exports = router;