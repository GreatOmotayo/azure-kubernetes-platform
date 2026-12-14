require("dotenv").config();

console.log("[Test] Loading Azure Monitor");

const { useAzureMonitor } = require("@azure/monitor-opentelemetry");

console.log("[Test] Azure Monitor package loaded");

console.log("[Test] Checking connection string");

const connectionString =
  process.env.APPLICATIONINSIGHTS_CONNECTION_STRING;

console.log("Connection string exists:", Boolean(connectionString));

console.log("[Test] Initializing Azure Monitor");

try {
  useAzureMonitor({
    azureMonitorExporterOptions: {
      connectionString,
    },
  });

  console.log("[Test] Azure Monitor initialization completed");
} catch (error) {
  console.error("[Test] Initialization error:", error);
  process.exit(1);
}