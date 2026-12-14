const { useAzureMonitor } = require("@azure/monitor-opentelemetry");

function initializeTelemetry() {
  const connectionString = process.env.APPLICATIONINSIGHTS_CONNECTION_STRING;

  if (!connectionString) {
    console.log(
      "Application Insights not configured; telemetry is disabled."
    );
    return;
  }

  useAzureMonitor({
    azureMonitorExporterOptions: {
      connectionString,
    },
  });

  console.log("Application Insights telemetry initialized.");
}

module.exports = { initializeTelemetry };