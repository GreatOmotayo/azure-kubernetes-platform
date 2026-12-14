const { pool } = require("../config/database");

async function create(payment) {
  const result = await pool.query(
    `INSERT INTO payments (
      id,
      order_id,
      customer_id,
      amount,
      currency,
      payment_method
    )
    VALUES ($1, $2, $3, $4, $5, $6)
    RETURNING
      id,
      order_id AS "orderId",
      customer_id AS "customerId",
      amount,
      currency,
      payment_method AS "paymentMethod",
      status,
      created_at AS "createdAt";`,
    [
      payment.id,
      payment.orderId,
      payment.customerId,
      payment.amount,
      payment.currency,
      payment.paymentMethod,
    ]
  );

  return result.rows[0];
}

async function findById(paymentId) {
  const result = await pool.query(
    `SELECT
      id,
      order_id AS "orderId",
      customer_id AS "customerId",
      amount,
      currency,
      payment_method AS "paymentMethod",
      status,
      created_at AS "createdAt",
      updated_at AS "updatedAt"
    FROM payments
    WHERE id = $1;`,
    [paymentId]
  );

  return result.rows[0] || null;
}

async function findByOrderId(orderId) {
  const result = await pool.query(
    `SELECT
      id,
      order_id AS "orderId",
      customer_id AS "customerId",
      amount,
      currency,
      payment_method AS "paymentMethod",
      status,
      created_at AS "createdAt"
    FROM payments
    WHERE order_id = $1
    ORDER BY created_at DESC;`,
    [orderId]
  );

  return result.rows;
}

module.exports = {
  create,
  findById,
  findByOrderId,
};