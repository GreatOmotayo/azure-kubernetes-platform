const { Pool } = require('pg');


const pool = new Pool({
  host: process.env.DB_HOST,
  port: Number(process.env.DB_PORT || 5432),
  database: process.env.DB_NAME,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  ssl: { rejectUnauthorized: true },

  max: 10,
  idleTimeoutMillis: 30000,
  connectionTimeoutMillis: 5000,
});

// Connection error handling
pool.on("error", (error) => {
  console.error("Unexpected PostgreSQL pool error:", error);
});

// Verify database connectivity

async function connectDatabase() {
  let client;

  try {
    console.log("Connecting to PostgreSQL...");
    console.log(`Database: ${process.env.DB_NAME}`);
    console.log(`Host: ${process.env.DB_HOST}`);
    console.log(`Port: ${process.env.DB_PORT || 5432}`);
    console.log(`User: ${process.env.DB_USER}`);

    client = await pool.connect();

    await client.query("SELECT 1");

    console.log("PostgreSQL connection established");
  } catch (error) {
    console.error("PostgreSQL connection failed:", {
      message: error.message,
      code: error.code,
      detail: error.detail,
      severity: error.severity,
      stack: error.stack
    });

    throw error;
  } finally {
    client?.release();
  }
}


// Close database connections
async function closeDatabase() {
  await pool.end();
  console.log("PostgreSQL connection pool closed");
}

module.exports = {
  pool,
  connectDatabase,
  closeDatabase,
};