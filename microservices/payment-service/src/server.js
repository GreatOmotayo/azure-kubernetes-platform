require("dotenv").config();

const { initializeTelemetry } = require("./telemetry");

initializeTelemetry();

const app = require("./app");
const { connectDatabase } = require("./config/database");

const PORT = process.env.PORT || 3003;

async function startServer() {
  try {
    await connectDatabase();

    app.listen(PORT, () => {
      console.log(`Payment Service running on port ${PORT}`);
    });
  } catch (error) {
    console.error("Failed to start Payment Service:", error);
    process.exit(1);
  }
}

startServer();