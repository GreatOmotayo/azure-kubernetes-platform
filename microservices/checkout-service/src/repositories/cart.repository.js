
const { pool } = require("../config/database");

// Create a cart
async function create(customerId) {
  const result = await pool.query(
    `
      INSERT INTO carts (id, customer_id)
      VALUES ($1, $2)
      RETURNING
        id,
        customer_id AS "customerId",
        created_at AS "createdAt";
    `,
    [`cart-${Date.now()}`, customerId]
  );

  return result.rows[0];
}

// Retrieve a cart and its items
async function findById(cartId) {
  const cartResult = await pool.query(
    `
      SELECT
        id,
        customer_id AS "customerId",
        created_at AS "createdAt",
        updated_at AS "updatedAt"
      FROM carts
      WHERE id = $1;
    `,
    [cartId]
  );

  if (cartResult.rowCount === 0) {
    return null;
  }

  const itemsResult = await pool.query(
    `
      SELECT
        id,
        product_id AS "productId",
        quantity
      FROM cart_items
      WHERE cart_id = $1
      ORDER BY id;
    `,
    [cartId]
  );

  return {
    ...cartResult.rows[0],
    items: itemsResult.rows,
  };
}

// Add a product or increase its existing quantity
async function addItem(cartId, productId, quantity) {
  const result = await pool.query(
    `
      INSERT INTO cart_items (cart_id, product_id, quantity)
      VALUES ($1, $2, $3)
      ON CONFLICT (cart_id, product_id)
      DO UPDATE SET
        quantity = cart_items.quantity + EXCLUDED.quantity,
        updated_at = NOW()
      RETURNING
        id,
        cart_id AS "cartId",
        product_id AS "productId",
        quantity;
    `,
    [cartId, productId, quantity]
  );

  await pool.query(
    "UPDATE carts SET updated_at = NOW() WHERE id = $1",
    [cartId]
  );

  return result.rows[0];
}

// Remove a product from a cart
async function removeItem(cartId, productId) {
  const result = await pool.query(
    `
      DELETE FROM cart_items
      WHERE cart_id = $1 AND product_id = $2
      RETURNING id;
    `,
    [cartId, productId]
  );

  if (result.rowCount > 0) {
    await pool.query(
      "UPDATE carts SET updated_at = NOW() WHERE id = $1",
      [cartId]
    );
  }

  return result.rowCount > 0;
}

module.exports = {
  create,
  findById,
  addItem,
  removeItem,
};
