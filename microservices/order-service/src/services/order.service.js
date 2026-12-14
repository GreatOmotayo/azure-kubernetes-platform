
const orderRepository = require("../repositories/order.repository");

// Create an order
async function createOrder(orderData) {
  const totalAmount = orderData.items.reduce(
    (total, item) => total + item.quantity * item.unitPrice,
    0
  );

  const order = {
    id: `order-${Date.now()}`,
    customerId: orderData.customerId,
    currency: orderData.currency || "CAD",
    totalAmount: Number(totalAmount.toFixed(2)),
    items: orderData.items,
  };

  return orderRepository.create(order);
}

// Retrieve an order
async function getOrder(orderId) {
  const order = await orderRepository.findById(orderId);

  if (!order) {
    const error = new Error("Order not found");
    error.status = 404;
    throw error;
  }

  return order;
}

// Retrieve customer orders
async function getCustomerOrders(customerId) {
  return orderRepository.findByCustomerId(customerId);
}

// Update order status
async function updateOrderStatus(orderId, status) {
  const order = await orderRepository.updateStatus(orderId, status);

  if (!order) {
    const error = new Error("Order not found");
    error.status = 404;
    throw error;
  }

  return order;
}

module.exports = {
  createOrder,
  getOrder,
  getCustomerOrders,
  updateOrderStatus,
};
