
const cartRepository = require("../repositories/cart.repository");

// Create a cart
async function createCart(customerId) {
  return cartRepository.create(customerId);
}

// Retrieve a cart
async function getCart(cartId) {
  const cart = await cartRepository.findById(cartId);

  if (!cart) {
    const error = new Error("Cart not found");
    error.status = 404;
    throw error;
  }

  return cart;
}

// Add a product to a cart
async function addItemToCart(cartId, productId, quantity) {
  const cart = await cartRepository.findById(cartId);

  if (!cart) {
    const error = new Error("Cart not found");
    error.status = 404;
    throw error;
  }

  return cartRepository.addItem(cartId, productId, quantity);
}

// Remove a product from a cart
async function removeItemFromCart(cartId, productId) {
  const cart = await cartRepository.findById(cartId);

  if (!cart) {
    const error = new Error("Cart not found");
    error.status = 404;
    throw error;
  }

  const removed = await cartRepository.removeItem(cartId, productId);

  if (!removed) {
    const error = new Error("Product not found in cart");
    error.status = 404;
    throw error;
  }

  return true;
}

module.exports = {
  createCart,
  getCart,
  addItemToCart,
  removeItemFromCart,
};
