async function getCheckoutDetails(cartId) {
  // Retrieve the customer's cart
  const cartResponse = await fetch(
    `${process.env.CART_SERVICE_URL}/carts/${cartId}`
  );

  if (!cartResponse.ok) {
    throw new Error("Unable to retrieve cart");
  }

  const cartResult = await cartResponse.json();
  const cart = cartResult.data;

  // Retrieve product details and prices
  const items = await Promise.all(
    cart.items.map(async (item) => {
      const productResponse = await fetch(
        `${process.env.PRODUCT_SERVICE_URL}/products/${item.productId}`
      );

      if (!productResponse.ok) {
        throw new Error(`Unable to retrieve product: ${item.productId}`);
      }

      const productResult = await productResponse.json();
      const product = productResult.data;

      return {
        productId: product.id,
        name: product.name,
        quantity: item.quantity,
        unitPrice: Number(product.price),
      };
    })
  );

  return {
    customerId: cart.customerId,
    currency: "CAD",
    items,
  };
}

async function createCheckout(checkoutData) {
  // Get cart and product details
  const checkout = await getCheckoutDetails(checkoutData.cartId);

  // Create the order
  const orderResponse = await fetch(
    `${process.env.ORDER_SERVICE_URL}/orders`,
    {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        customerId: checkout.customerId,
        currency: checkout.currency,
        items: checkout.items.map((item) => ({
          productId: item.productId,
          quantity: item.quantity,
          unitPrice: item.unitPrice,
        })),
      }),
    }
  );

  if (!orderResponse.ok) {
    throw new Error("Unable to create order");
  }

  const orderResult = await orderResponse.json();
  const order = orderResult.data;

  // Create the payment
  const paymentResponse = await fetch(
    `${process.env.PAYMENT_SERVICE_URL}/payments`,
    {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        orderId: order.id,
        customerId: checkout.customerId,
        amount: order.totalAmount,
        currency: order.currency,
        paymentMethod: checkoutData.paymentMethod,
      }),
    }
  );

  if (!paymentResponse.ok) {
    throw new Error("Unable to create payment");
  }

  const paymentResult = await paymentResponse.json();

  return {
    order: order,
    payment: paymentResult.data,
  };
}

module.exports = {
  getCheckoutDetails,
  createCheckout
};