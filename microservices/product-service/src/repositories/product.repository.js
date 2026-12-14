const { pool } = require("../config/database");

async function findAll() {
  const result = await pool.query(`
    SELECT
      id,
      name,
      description,
      price,
      currency,
      in_stock AS "inStock",
      created_at AS "createdAt",
      updated_at AS "updatedAt"
    FROM products
    ORDER BY created_at DESC;
  `);

  return result.rows;
}

async function findById(id) {
  const result = await pool.query(
    `
      SELECT
        id,
        name,
        description,
        price,
        currency,
        in_stock AS "inStock",
        created_at AS "createdAt",
        updated_at AS "updatedAt"
      FROM products
      WHERE id = $1;
    `,
    [id]
  );

  return result.rows[0] || null;
}

async function create(product) {
  const result = await pool.query(
    `
      INSERT INTO products (
        id,
        name,
        description,
        price,
        currency,
        in_stock
      )
      VALUES ($1, $2, $3, $4, $5, $6)
      RETURNING
        id,
        name,
        description,
        price,
        currency,
        in_stock AS "inStock",
        created_at AS "createdAt",
        updated_at AS "updatedAt";
    `,
    [
      product.id,
      product.name,
      product.description,
      product.price,
      product.currency,
      product.inStock,
    ]
  );

  return result.rows[0];
}

async function update(id, product) {
  const result = await pool.query(
    `
      UPDATE products
      SET
        name = $2,
        description = $3,
        price = $4,
        currency = $5,
        in_stock = $6,
        updated_at = NOW()
      WHERE id = $1
      RETURNING
        id,
        name,
        description,
        price,
        currency,
        in_stock AS "inStock",
        created_at AS "createdAt",
        updated_at AS "updatedAt";
    `,
    [
      id,
      product.name,
      product.description,
      product.price,
      product.currency,
      product.inStock,
    ]
  );

  return result.rows[0] || null;
}

async function deleteById(id) {
  const result = await pool.query(
    `
      DELETE FROM products
      WHERE id = $1
      RETURNING id;
    `,
    [id]
  );

  return result.rowCount > 0;
}

module.exports = {
  findAll,
  findById,
  create,
  update,
  deleteById,
};