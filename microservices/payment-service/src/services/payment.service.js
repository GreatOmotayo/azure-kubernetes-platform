const paymentRepository = require("../repositories/payment.repository");

async function createPayment(paymentData) {
  const payment = {
    id: `payment-${Date.now()}`,
    orderId: paymentData.orderId,
    customerId: paymentData.customerId,
    amount: paymentData.amount,
    currency: paymentData.currency || "CAD",
    paymentMethod: paymentData.paymentMethod,
  };

  return paymentRepository.create(payment);
}

async function getPayment(paymentId) {
  const payment = await paymentRepository.findById(paymentId);

  if (!payment) {
    const error = new Error("Payment not found");
    error.status = 404;
    throw error;
  }

  return payment;
}

async function getOrderPayments(orderId) {
  return paymentRepository.findByOrderId(orderId);
}

module.exports = {
  createPayment,
  getPayment,
  getOrderPayments,
};