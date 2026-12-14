const checkoutService = require("../services/checkout.service");

async function createCheckout(req, res, next) {
  try {
    const result = await checkoutService.createCheckout(req.body);

    res.status(201).json({
      message: "Checkout completed successfully",
      data: result,
    });
  } catch (error) {
    next(error);
  }
}

module.exports = {
  createCheckout,
};