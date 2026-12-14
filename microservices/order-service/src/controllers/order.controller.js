const orderService = require("../services/order.service");

async function createOrder(req, res, next) {
  try {
    const order = await orderService.createOrder(req.body);

    res.status(201).json({
      data: order,
    });
  } catch (error) {
    next(error);
  }
}

async function getOrder(req, res, next) {
  try {
    const order = await orderService.getOrder(req.params.id);

    res.status(200).json({
      data: order,
    });
  } catch (error) {
    next(error);
  }
}

async function getCustomerOrders(req, res, next) {
  try {
    const orders = await orderService.getCustomerOrders(
      req.params.customerId
    );

    res.status(200).json({
      data: orders,
    });
  } catch (error) {
    next(error);
  }
}

async function updateOrderStatus(req, res, next) {
  try {
    const order = await orderService.updateOrderStatus(
      req.params.id,
      req.body.status
    );

    res.status(200).json({
      data: order,
    });
  } catch (error) {
    next(error);
  }
}

module.exports = {
  createOrder,
  getOrder,
  getCustomerOrders,
  updateOrderStatus,
};