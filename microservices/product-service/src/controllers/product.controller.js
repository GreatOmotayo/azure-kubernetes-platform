const productService = require("../services/product.service");

async function getAllProducts(req, res, next) {
  try {
    const products = await productService.getAllProducts();

    res.status(200).json({
      data: products,
      count: products.length,
    });
  } catch (error) {
    next(error);
  }
}

async function getProductById(req, res, next) {
  try {
    const product = await productService.getProductById(
      req.params.id
    );

    res.status(200).json({
      data: product,
    });
  } catch (error) {
    next(error);
  }
}

async function createProduct(req, res, next) {
  try {
    const product = await productService.createProduct(req.body);

    res.status(201).json({
      data: product,
    });
  } catch (error) {
    next(error);
  }
}

async function updateProduct(req, res, next) {
  try {
    const product = await productService.updateProduct(
      req.params.id,
      req.body
    );

    res.status(200).json({
      data: product,
    });
  } catch (error) {
    next(error);
  }
}

async function deleteProduct(req, res, next) {
  try {
    await productService.deleteProduct(req.params.id);

    res.status(204).send();
  } catch (error) {
    next(error);
  }
}

async function testError500(req, res) {
  return res.status(500).json({
    error: "Internal Server Error",
    message: "Simulated HTTP 500 error",
    service: "product-service"
  });
}

async function testError503(req, res) {
  return res.status(503).json({
    error: "Service Unavailable",
    message: "Simulated HTTP 503 error",
    service: "product-service"
  });
}

async function simulateLatency(req, res) {
  const delay = 5000; // 5 seconds

  await new Promise(resolve => setTimeout(resolve, delay));

  return res.status(200).json({
    message: "Simulated latency response",
    service: "product-service",
    latency: `${delay}ms`
  });
}



module.exports = {
  getAllProducts,
  getProductById,
  createProduct,
  updateProduct,
  deleteProduct,
  testError500,
  testError503,
  simulateLatency
};