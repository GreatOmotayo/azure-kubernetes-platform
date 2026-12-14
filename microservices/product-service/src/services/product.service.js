const productRepository = require("../repositories/product.repository");
const AppError = require("../utils/app-error");

class ProductError extends Error {
  constructor(message, code, statusCode) {
    super(message);

    this.name = "ProductError";
    this.code = code;
    this.statusCode = statusCode;
  }
}

async function getAllProducts() {
  return productRepository.findAll();
}

async function getProductById(id) {
  const product = await productRepository.findById(id);

  if (!product) {
    throw new AppError(
    "Product not found",
    404,
    "PRODUCT_NOT_FOUND"
    );
  }

  return product;
}

async function createProduct(product) {
  if (!product.id || !product.name) {
    throw new ProductError(
      "Product ID and name are required",
      "INVALID_PRODUCT",
      400
    );
  }

  if (
    product.price === undefined ||
    product.price === null ||
    !Number.isFinite(Number(product.price)) ||
    Number(product.price) < 0
  ) {
    throw new ProductError(
      "Product price must be a valid non-negative number",
      "INVALID_PRODUCT_PRICE",
      400
    );
  }

  if (
    typeof product.currency !== "string" ||
    !/^[A-Za-z]{3}$/.test(product.currency)
  ) {
    throw new ProductError(
      "Currency must be a three-letter code",
      "INVALID_CURRENCY",
      400
    );
  }

  try {
    return await productRepository.create({
      ...product,
      price: Number(product.price),
      currency: product.currency.toUpperCase(),
      inStock: product.inStock ?? true,
    });
  } catch (error) {
    if (error.code === "23505") {
      throw new ProductError(
        "A product with this ID already exists",
        "PRODUCT_ALREADY_EXISTS",
        409
      );
    }

    throw error;
  }
}

async function updateProduct(id, product) {
  if (!id) {
    throw new ProductError(
      "Product ID is required",
      "INVALID_PRODUCT_ID",
      400
    );
  }

  const existingProduct = await productRepository.findById(id);

  if (!existingProduct) {
    throw new ProductError(
      "Product not found",
      "PRODUCT_NOT_FOUND",
      404
    );
  }

  if (!product.name || !product.name.trim()) {
    throw new ProductError(
      "Product name is required",
      "INVALID_PRODUCT",
      400
    );
  }

  if (
    product.price === undefined ||
    product.price === null ||
    !Number.isFinite(Number(product.price)) ||
    Number(product.price) < 0
  ) {
    throw new ProductError(
      "Product price must be a valid non-negative number",
      "INVALID_PRODUCT_PRICE",
      400
    );
  }

  if (
    typeof product.currency !== "string" ||
    !/^[A-Za-z]{3}$/.test(product.currency)
  ) {
    throw new ProductError(
      "Currency must be a three-letter code",
      "INVALID_CURRENCY",
      400
    );
  }

  return productRepository.update(id, {
    ...product,
    name: product.name.trim(),
    price: Number(product.price),
    currency: product.currency.toUpperCase(),
    inStock: product.inStock ?? existingProduct.inStock,
  });
}

async function deleteProduct(id) {
  const deleted = await productRepository.deleteById(id);

  if (!deleted) {
    throw new ProductError(
      "Product not found",
      "PRODUCT_NOT_FOUND",
      404
    );
  }

  return true;
}

module.exports = {
  ProductError,
  getAllProducts,
  getProductById,
  createProduct,
  updateProduct,
  deleteProduct,
};