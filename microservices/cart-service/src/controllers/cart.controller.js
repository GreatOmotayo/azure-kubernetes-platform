
const cartService = require("../services/cart.service");

// POST /carts
async function createCart(req, res, next) {
  try {
    const cart = await cartService.createCart(
      req.body.customerId
    );

    res.status(201).json({ data: cart });
  } catch (error) {
    next(error);
  }
}

// GET /carts/:id
async function getCart(req, res, next) {
  try {
    const cart = await cartService.getCart(req.params.id);

    res.status(200).json({ data: cart });
  } catch (error) {
    next(error);
  }
}

// POST /carts/:id/items
async function addItem(req, res, next) {
  try {
    const item = await cartService.addItemToCart(
      req.params.id,
      req.body.productId,
      req.body.quantity
    );

    res.status(201).json({ data: item });
  } catch (error) {
    next(error);
  }
}

// DELETE /carts/:id/items/:productId
async function removeItem(req, res, next) {
  try {
    await cartService.removeItemFromCart(
      req.params.id,
      req.params.productId
    );

    res.status(204).send();
  } catch (error) {
    next(error);
  }
}

module.exports = {
  createCart,
  getCart,
  addItem,
  removeItem,
};
