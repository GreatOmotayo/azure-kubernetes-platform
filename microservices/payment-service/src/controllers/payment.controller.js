const paymentService = require("../services/payment.service");

async function createPayment(req, res, next) {
  try {
    const payment = await paymentService.createPayment(req.body);

    res.status(201).json({
      data: payment,
    });
  } catch (error) {
    next(error);
  }
}

async function getPayment(req, res, next) {
  try {
    const payment = await paymentService.getPayment(req.params.id);

    res.status(200).json({
      data: payment,
    });
  } catch (error) {
    next(error);
  }
}

async function getOrderPayments(req, res, next) {
  try {
    const payments = await paymentService.getOrderPayments(
      req.params.orderId
    );

    res.status(200).json({
      data: payments,
    });
  } catch (error) {
    next(error);
  }
}

module.exports = {
  createPayment,
  getPayment,
  getOrderPayments,
};