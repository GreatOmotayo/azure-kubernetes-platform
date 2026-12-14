
require("dotenv").config();

const fs = require("fs");
const path = require("path");
const { pool } = require("../src/config/database");

async function runMigrations() {
  console.log("Starting Order Service migrations...");

  const migrationsDirectory = path.join(
    __dirname,
    "../database/migrations"
  );

  const files = fs
    .readdirSync(migrationsDirectory)
    .filter((file) => file.endsWith(".sql"))
    .sort();

  console.log("Migration files:", files);

  const client = await pool.connect();

  try {
    await client.query(`
      CREATE TABLE IF NOT EXISTS schema_migrations (
        id SERIAL PRIMARY KEY,
        filename VARCHAR(255) NOT NULL UNIQUE,
        executed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
      );
    `);

    for (const file of files) {
      const result = await client.query(
        "SELECT filename FROM schema_migrations WHERE filename = $1",
        [file]
      );

      if (result.rowCount > 0) {
        console.log("Already executed:", file);
        continue;
      }

      console.log("Running:", file);

      const sql = fs.readFileSync(
        path.join(migrationsDirectory, file),
        "utf8"
      );

      await client.query("BEGIN");

      try {
        await client.query(sql);

        await client.query(
          "INSERT INTO schema_migrations (filename) VALUES ($1)",
          [file]
        );

        await client.query("COMMIT");
        console.log("Completed:", file);
      } catch (error) {
        await client.query("ROLLBACK");
        throw error;
      }
    }

    console.log("Order Service migrations completed.");
  } finally {
    client.release();
    await pool.end();
  }
}

runMigrations().catch((error) => {
  console.error("Migration failed:", error);
  process.exitCode = 1;
});
