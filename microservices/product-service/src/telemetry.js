const { useAzureMonitor } = require("@azure/monitor-opentelemetry");

function initializeTelemetry() {
  console.log("[Telemetry] Starting initialization...");

  const connectionString =
    process.env.APPLICATIONINSIGHTS_CONNECTION_STRING;

  if (!connectionString) {
    console.log("[Telemetry] No connection string; telemetry disabled.");
    return;
  }

  try {
    console.log("[Telemetry] Calling useAzureMonitor...");

    useAzureMonitor({
      azureMonitorExporterOptions: {
        connectionString,
      },
    });

    console.log("[Telemetry] Initialization completed.");
  } catch (error) {
    console.error("[Telemetry] Initialization failed:", error);
    throw error;
  }
}

module.exports = { initializeTelemetry };




