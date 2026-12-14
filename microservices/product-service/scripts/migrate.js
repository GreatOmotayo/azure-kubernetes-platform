
require("dotenv").config();

const fs = require("fs");
const path = require("path");
const { pool } = require("../src/config/database");

async function runMigrations() {
  console.log("Starting migration...");

  const migrationsDirectory = path.join(
    __dirname,
    "../database/migrations"
  );

  console.log("Migration directory:", migrationsDirectory);

  const files = fs
    .readdirSync(migrationsDirectory)
    .filter((file) => file.endsWith(".sql"))
    .sort();

  console.log("Migration files:", files);

  const client = await pool.connect();
  console.log("Connected to PostgreSQL.");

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

      await client.query(sql);

      await client.query(
        "INSERT INTO schema_migrations (filename) VALUES ($1)",
        [file]
      );

      console.log("Completed:", file);
    }

    console.log("All migrations completed.");
  } finally {
    client.release();
    await pool.end();
  }
}

runMigrations().catch((error) => {
  console.error("Migration error:", error);
  process.exitCode = 1;
});
