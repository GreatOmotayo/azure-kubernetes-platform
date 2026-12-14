
const { pool } = require("../config/database");

// Create an order and its items
async function create(order) {
  const client = await pool.connect();

  try {
    await client.query("BEGIN");

    const orderResult = await client.query(
      `
        INSERT INTO orders (
          id,
          customer_id,
          total_amount,
          currency
        )
        VALUES ($1, $2, $3, $4)
        RETURNING
          id,
          customer_id AS "customerId",
          total_amount AS "totalAmount",
          currency,
          status,
          created_at AS "createdAt";
      `,
      [
        order.id,
        order.customerId,
        order.totalAmount,
        order.currency,
      ]
    );

    for (const item of order.items) {
      await client.query(
        `
          INSERT INTO order_items (
            order_id,
            product_id,
            quantity,
            unit_price
          )
          VALUES ($1, $2, $3, $4);
        `,
        [
          order.id,
          item.productId,
          item.quantity,
          item.unitPrice,
        ]
      );
    }

    await client.query("COMMIT");

    return {
      ...orderResult.rows[0],
      items: order.items,
    };
  } catch (error) {
    await client.query("ROLLBACK");
    throw error;
  } finally {
    client.release();
  }
}

// Retrieve an order by ID
async function findById(orderId) {
  const orderResult = await pool.query(
    `
      SELECT
        id,
        customer_id AS "customerId",
        total_amount AS "totalAmount",
        currency,
        status,
        created_at AS "createdAt",
        updated_at AS "updatedAt"
      FROM orders
      WHERE id = $1;
    `,
    [orderId]
  );

  if (orderResult.rowCount === 0) {
    return null;
  }

  const itemsResult = await pool.query(
    `
      SELECT
        product_id AS "productId",
        quantity,
        unit_price AS "unitPrice"
      FROM order_items
      WHERE order_id = $1;
    `,
    [orderId]
  );

  return {
    ...orderResult.rows[0],
    items: itemsResult.rows,
  };
}

// Retrieve all orders belonging to a customer
async function findByCustomerId(customerId) {
  const result = await pool.query(
    `
      SELECT
        id,
        customer_id AS "customerId",
        total_amount AS "totalAmount",
        currency,
        status,
        created_at AS "createdAt"
      FROM orders
      WHERE customer_id = $1
      ORDER BY created_at DESC;
    `,
    [customerId]
  );

  return result.rows;
}

// Update order status
async function updateStatus(orderId, status) {
  const result = await pool.query(
    `
      UPDATE orders
      SET
        status = $2,
        updated_at = NOW()
      WHERE id = $1
      RETURNING
        id,
        customer_id AS "customerId",
        total_amount AS "totalAmount",
        currency,
        status,
        updated_at AS "updatedAt";
    `,
    [orderId, status]
  );

  return result.rows[0] || null;
}

module.exports = {
  create,
  findById,
  findByCustomerId,
  updateStatus,
};
