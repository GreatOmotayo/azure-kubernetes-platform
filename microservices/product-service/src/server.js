require("dotenv").config();

const { initializeTelemetry } = require("./telemetry");

initializeTelemetry();

console.log("[Startup] Loading application...");

const app = require("./app");

console.log("[Startup] Application loaded.");


const { connectDatabase } = require("./config/database");

const PORT = process.env.PORT || 3000;

async function startServer() {
  try {
  
    await connectDatabase();
    console.log("[Startup] Starting HTTP server...");

    app.listen(PORT, () => {
      console.log(`Product Service listening on port ${PORT}`);
    });
  } catch (error) {
    console.error("Telemetry or server startup failed:");
    console.error(error);
    process.exit(1);
  }
}

startServer();
