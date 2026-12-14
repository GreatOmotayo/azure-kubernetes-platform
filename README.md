# Enterprise Azure Kubernetes Platform: Infrastructure, Observability & Reliability Engineering

**Microsoft Azure | Terraform | Azure Kubernetes Service | Kubernetes | Azure Monitor | Managed Prometheus | Managed Grafana | Application Insights**

## 1. Project Overview

This project demonstrates the design, deployment and operation of an enterprise-style Azure Kubernetes platform using Terraform and Microsoft Azure services.

The platform brings together infrastructure automation, cloud networking, identity and access management, Kubernetes orchestration, application deployment, database connectivity, centralized observability and operational alerting.

The infrastructure was provisioned and tested, and an ecommerce microservices application was successfully deployed and operated on the AKS cluster. The implementation demonstrates how Azure infrastructure components integrate to provide a secure, scalable and observable environment for containerized applications.

The project focuses on three engineering areas:

1. **Infrastructure Engineering:** Provisioning Azure resources, designing networking, configuring AKS, managing identities, integrating Key Vault and establishing private database connectivity.
2. **Observability Engineering:** Collecting Kubernetes logs, events, metrics and application telemetry through Azure Monitor, Log Analytics, Managed Prometheus and Application Insights.
3. **Reliability Engineering:** Monitoring platform and application health, building operational dashboards, configuring alert rules and validating monitoring behaviour.

### Project objectives

- Build reusable Azure infrastructure modules using Terraform.
- Deploy and configure an Azure Kubernetes Service cluster.
- Implement secure identity integration using managed identities and workload identity.
- Establish private connectivity between AKS and Azure Database for PostgreSQL.
- Deploy a multi-service ecommerce application using Kubernetes and Helm.
- Implement Kubernetes and application-level observability.
- Build operational dashboards using Azure Managed Grafana.
- Configure monitoring alerts and notification routing.
- Demonstrate practical platform operations and troubleshooting.

---

## 2. Solution Architecture

The architecture consists of interconnected Azure infrastructure, Kubernetes, application, data and monitoring components.

### High-level architecture

```mermaid
flowchart TB
    subgraph Azure["Microsoft Azure"]
        subgraph Network["Virtual Network - 10.10.0.0/16"]
            AKSS["AKS Subnet<br/>10.10.0.0/20"]
            PGS["PostgreSQL Subnet<br/>10.10.16.0/24"]
        end

        subgraph Kubernetes["Azure Kubernetes Service"]
            SYSTEM["System Node Pool"]
            USER["User Node Pool"]

            subgraph Namespace["Development Namespace"]
                PRODUCTS["Products Service"]
                CART["Cart Service"]
                ORDER["Order Service"]
                PAYMENT["Payment Service"]
                CHECKOUT["Checkout Service"]
            end
        end

        ACR["Azure Container Registry"]
        IDENTITY["User-Assigned Managed Identity"]
        KV["Azure Key Vault"]
        PG["Azure Database for PostgreSQL"]
        DNS["Private DNS Zone"]

        LAW["Log Analytics Workspace"]
        AMW["Azure Monitor Workspace"]
        AI["Application Insights"]
        GRAF["Azure Managed Grafana"]
        ALERT["Azure Monitor Alert Rules"]
        AG["Action Group"]
    end

    ACR -->|"Image pulls"| Kubernetes
    IDENTITY -->|"Identity integration"| Kubernetes
    KV -->|"Secrets integration"| Namespace
    Namespace -->|"Private database connection"| PG
    DNS -->|"Private name resolution"| PG
    Kubernetes -->|"Logs and Kubernetes events"| LAW
    Kubernetes -->|"Prometheus metrics"| AMW
    Namespace -->|"Application telemetry"| AI
    AI --> LAW
    LAW --> GRAF
    AMW --> GRAF
    LAW --> ALERT
    AMW --> ALERT
    ALERT --> AG
```

### Screenshot 01 — Azure platform architecture

![Screenshot 01 - Azure platform architecture](screenshot/01-azure-platform-architecture.png)

*Capture the overall Azure resource layout showing the resource group and the major platform resources.*

### Platform telemetry architecture

```mermaid
flowchart LR
    subgraph Sources["Telemetry Sources"]
        CL["Container Logs"]
        KE["Kubernetes Events"]
        KI["Pod and Node Inventory"]
        KM["Kubernetes Metrics"]
        AT["Application Requests,<br/>Dependencies and Exceptions"]
    end

    CI["Container Insights"]
    DCR1["Container Insights DCR"]
    DCR2["Prometheus DCR"]
    LAW["Log Analytics"]
    AMW["Azure Monitor Workspace"]
    AI["Application Insights"]
    GRAF["Azure Managed Grafana"]
    KQL["KQL Alert Rules"]
    PR["Prometheus Alert Rules"]
    AG["Azure Monitor Action Group"]

    CL --> CI
    KE --> CI
    KI --> CI
    CI --> DCR1 --> LAW
    KM --> DCR2 --> AMW
    AT --> AI --> LAW
    LAW --> GRAF
    AMW --> GRAF
    LAW --> KQL
    AMW --> PR
    KQL --> AG
    PR --> AG
```

### Architecture responsibilities

| Layer | Azure/Kubernetes components | Responsibility |
|---|---|---|
| Infrastructure | Terraform, Resource Group | Automated infrastructure provisioning |
| Networking | VNet, subnets, private DNS | Network isolation and private connectivity |
| Compute | AKS, node pools | Container orchestration and workload execution |
| Container images | Azure Container Registry | Private image storage and distribution |
| Identity | Managed identities, OIDC, workload identity | Secure authentication and authorization |
| Secrets | Azure Key Vault | Centralized application secret management |
| Database | PostgreSQL Flexible Server | Persistent application data |
| Ingress | F5 NGINX Ingress Controller | External application traffic routing |
| Logging | Container Insights, Log Analytics | Kubernetes logs, events and inventory |
| Metrics | Managed Prometheus | Kubernetes metrics collection |
| Application monitoring | Application Insights | Application performance and dependency telemetry |
| Visualization | Azure Managed Grafana | Operational and application dashboards |
| Alerting | Azure Monitor, Action Groups | Detection and notification of operational issues |

---

## 3. Technology Stack

| Category | Technology |
|---|---|
| Cloud platform | Microsoft Azure |
| Infrastructure as Code | Terraform |
| Terraform provider | AzureRM |
| Container orchestration | Azure Kubernetes Service |
| Container registry | Azure Container Registry |
| Networking | Azure Virtual Network |
| Kubernetes networking | Azure CNI Overlay |
| Network policies | Calico |
| Load balancing | Azure Standard Load Balancer |
| Identity | Microsoft Entra ID |
| Authentication | Managed Identity, OIDC, Workload Identity |
| Secrets management | Azure Key Vault |
| Database | Azure Database for PostgreSQL Flexible Server |
| Application platform | Node.js and Express |
| Kubernetes deployment | Kubernetes manifests and Helm |
| Ingress | F5 NGINX Ingress Controller |
| Certificate management | cert-manager and Let's Encrypt |
| Kubernetes logging | Azure Monitor Container Insights |
| Log analytics | Log Analytics and KQL |
| Metrics monitoring | Azure Monitor Managed Prometheus |
| Application monitoring | Application Insights |
| Application instrumentation | Azure Monitor OpenTelemetry |
| Dashboards | Azure Managed Grafana |
| Alerting | Azure Monitor Alert Rules and Action Groups |

---

## 4. Repository Structure

The repository separates Terraform infrastructure, reusable modules, Kubernetes configurations, Helm deployment resources, application source code and operational scripts.

```text
aks-kubernetes-platform/
│
├── terraform/
│   ├── environments/
│   │   └── development/
│   │       ├── main/
│   │       │   ├── main.tf
│   │       │   ├── providers.tf
│   │       │   ├── variables.tf
│   │       │   └── outputs.tf
│   │       │
│   │       └── grafana/
│   │           ├── main.tf
│   │           ├── providers.tf
│   │           ├── remote_state.tf
│   │           └── variables.tf
│   │
│   └── modules/
│       ├── acr/
│       ├── aks/
│       ├── alerting/
│       ├── app_insight/
│       ├── availability_monitoring/
│       ├── data_collection/
│       ├── diagnostic-setting/
│       ├── dns_zone/
│       ├── grafana/
│       ├── identity/
│       ├── key-vault/
│       ├── log_analytics/
│       ├── monitor_workspace/
│       ├── network/
│       ├── postgres/
│       ├── resource_group/
│       └── storage/
│
├── helm/
│   └── ecommerce-platform/
│
├── k8s/
├── kubernetes/
├── microservices/
├── oldmicroservices/
├── scripts/
├── screenshot/
└── README.md
```

### Terraform architecture

Terraform is structured around reusable modules and environment-specific root configurations.

The main development environment manages the Azure platform infrastructure. A separate Grafana environment manages Grafana folders and dashboards and reads required infrastructure outputs through Terraform remote state.

The Terraform state files are separated:

| Terraform configuration | State key |
|---|---|
| Core Azure infrastructure | `kubernetes-platform.tfstate` |
| Grafana configuration | `aks-grafana.tfstate` |

This separation allows the core infrastructure and Grafana configuration to be managed independently.

### Terraform module responsibilities

| Module | Responsibility |
|---|---|
| `resource_group` | Creates the Azure resource group |
| `network` | Creates the virtual network and subnets |
| `identity` | Provisions managed identity resources |
| `acr` | Provisions Azure Container Registry |
| `aks` | Creates AKS and configures node pools |
| `key-vault` | Provisions Key Vault and access configuration |
| `storage` | Provisions Azure Storage resources |
| `log_analytics` | Creates the Log Analytics workspace |
| `app_insight` | Creates workspace-based Application Insights |
| `monitor_workspace` | Creates the Azure Monitor workspace |
| `data_collection` | Configures DCEs, DCRs and associations |
| `grafana` | Provisions Azure Managed Grafana |
| `alerting` | Configures alert rules and Action Groups |
| `dns_zone` | Creates private DNS resources and VNet links |
| `postgres` | Provisions PostgreSQL Flexible Server |
| `availability_monitoring` | Configures application availability monitoring |
| `diagnostic-setting` | Configures Azure diagnostic settings |

### Terraform workflow

The standard Terraform workflow is:

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```

Terraform provides a repeatable deployment process and allows infrastructure changes to be reviewed before they are applied.

### Screenshot 02 — Terraform infrastructure deployment

![Screenshot 02 - Terraform infrastructure deployment](screenshot/02-terraform-infrastructure-deployment.png)

*Capture a successful Terraform plan/apply or deployment result showing the infrastructure provisioning process.*

---

## 5. Azure Infrastructure and Networking

### Azure environment

The development environment uses the following primary resources:

| Resource | Name |
|---|---|
| Resource group | `rg-aks-kubernetes-development` |
| AKS cluster | `aks-kubernetes-development` |
| Region | `centralus` |
| Virtual network | `vnet-aks-kubernetes-development` |
| Log Analytics workspace | `aks-log-analytics` |
| Azure Monitor workspace | `aks-monitor-workspace` |
| PostgreSQL private DNS zone | `aks-ecommerce.postgres.database.azure.com` |

### Virtual network design

The platform uses a dedicated virtual network with separate subnets for Kubernetes compute and the managed database.

| Network resource | CIDR | Purpose |
|---|---|---|
| Virtual network | `10.10.0.0/16` | Main network address space |
| AKS subnet | `10.10.0.0/20` | AKS node networking |
| PostgreSQL subnet | `10.10.16.0/24` | PostgreSQL delegated subnet |

The subnet design separates the Kubernetes environment from the database network integration.

### AKS networking

The cluster uses:

- Azure CNI Overlay.
- Calico network policy.
- Azure Standard Load Balancer.
- Load Balancer outbound connectivity.

Azure CNI Overlay provides pod networking through an overlay network. This helps manage VNet address consumption as the number of pods increases.

Calico provides Kubernetes network-policy capabilities, allowing traffic controls to be applied between workloads.

### Private PostgreSQL connectivity

Azure Database for PostgreSQL Flexible Server is integrated with the virtual network using a delegated subnet.

Public network access is disabled, and private DNS provides name resolution for the database endpoint.

The application connectivity path is:

```mermaid
flowchart LR
    POD["Application Pod"]
    AKS["AKS Networking"]
    VNET["Azure Virtual Network"]
    DNS["Private DNS Resolution"]
    SUBNET["PostgreSQL Delegated Subnet"]
    PG["PostgreSQL Flexible Server"]

    POD --> AKS --> VNET
    VNET --> DNS
    VNET --> SUBNET --> PG
```

The database hostname is the server endpoint used by application clients. The private DNS zone provides the DNS namespace through which the endpoint resolves privately within the network.

### Screenshot 03 — Azure virtual network and subnet configuration

![Screenshot 03 - Azure virtual network and subnet configuration](screenshot/03-azure-network-and-subnets.png)

*Capture the VNet overview and subnet configuration showing the AKS and PostgreSQL subnet address spaces.*

### Screenshot 04 — Private PostgreSQL connectivity

![Screenshot 04 - Private PostgreSQL connectivity](screenshot/04-private-postgresql-connectivity.png)

*Capture the PostgreSQL Flexible Server networking configuration and private DNS integration.*

---

## 6. Azure Kubernetes Service

### Cluster configuration

The AKS cluster is provisioned through Terraform and configured with:

- Standard AKS tier.
- User-assigned managed identity.
- Microsoft Entra ID integration.
- Azure RBAC.
- OIDC issuer.
- Kubernetes workload identity.
- Azure CNI Overlay.
- Calico network policy.
- Standard Load Balancer.
- Container Insights integration.
- Key Vault Secrets Provider integration.

### Node-pool architecture

The cluster separates system components from application workloads.

| Node pool | VM size | Configuration | Purpose |
|---|---|---|---|
| System node pool | `Standard_D2s_v3` | 1 node | Kubernetes system components |
| User node pool | `Standard_D2s_v3` | Autoscaling enabled; 2 nodes observed during implementation | Application workloads |

The system node pool provides capacity for Kubernetes system services, while the user node pool runs application workloads.

This separation allows application capacity to scale independently from the system components.

### Kubernetes workload management

The platform supports workload management through:

- Kubernetes Deployments.
- Kubernetes Services.
- Health probes.
- Horizontal Pod Autoscaling.
- PodDisruptionBudgets.
- Namespace-level Pod Security Admission.
- Workload identity integration.

### Health probes

The ecommerce application uses three Kubernetes health-probe mechanisms.

| Probe | Purpose |
|---|---|
| Startup probe | Determines whether the application has completed initialization |
| Readiness probe | Determines whether the application can receive traffic |
| Liveness probe | Determines whether the container should be restarted |

A startup probe is particularly useful for applications that require additional time to initialize.

When a startup probe is configured, Kubernetes waits for it to succeed before beginning readiness and liveness probe checks for that container.

### Autoscaling

The products workload uses Horizontal Pod Autoscaling.

The configured example includes:

- Minimum replicas: 2
- Maximum replicas: 4
- CPU utilization target: 70%
- Memory utilization target: 80%

This allows the workload to adjust its replica count according to resource utilization.

### Pod disruption management

PodDisruptionBudgets are used to maintain workload availability during supported voluntary disruptions.

The products workload uses a minimum available replica configuration of one.

### Pod Security Admission

The development namespace uses the following Pod Security Admission labels:

```yaml
pod-security.kubernetes.io/audit: restricted
pod-security.kubernetes.io/warn: restricted
pod-security.kubernetes.io/enforce: baseline
```

This enforces baseline policy while auditing and warning about restricted-policy violations.

### Screenshot 05 — AKS cluster and node pools

![Screenshot 05 - AKS cluster and node pools](screenshot/05-aks-cluster-node-pools.png)

*Capture the AKS cluster overview and node-pool configuration showing the system and user pools.*

### Screenshot 06 — Kubernetes workloads and autoscaling

![Screenshot 06 - Kubernetes workloads and autoscaling](screenshot/06-kubernetes-workloads-autoscaling.png)

*Capture the development namespace workloads, pod status, deployments and HPA configuration.*

---

## 7. Identity, Access and Secrets Management

### Managed identity

The platform uses a user-assigned managed identity to support AKS integration with Azure resources.

Managed identities eliminate the need to store long-lived service principal credentials in cluster configuration.

Different identities are used for different responsibilities, including cluster-level access, node image pulls, workload access and Grafana monitoring access.

### Workload identity and OIDC

AKS workload identity uses the cluster's OIDC issuer and federated identity credentials to authenticate Kubernetes workloads to Azure services.

The authentication flow is:

```mermaid
flowchart LR
    SA["Kubernetes Service Account"]
    OIDC["AKS OIDC Issuer"]
    FED["Federated Identity Credential"]
    UAMI["Azure Managed Identity"]
    AZURE["Azure Resource"]

    SA -->|"OIDC token"| OIDC
    OIDC --> FED
    FED --> UAMI
    UAMI -->|"Azure access token"| AZURE
```

This provides an identity-based authentication mechanism without embedding Azure client secrets in application containers.

### Azure Key Vault

Azure Key Vault stores application secrets, including:

- Application Insights connection string.
- PostgreSQL credentials.

The AKS Key Vault Secrets Provider integration makes selected secrets available to workloads.

Secret rotation is enabled in the AKS Key Vault Secrets Provider configuration.

The application consumes secret values through its runtime environment or Kubernetes secret integration. Credentials are not hardcoded in application source code.

### Azure Container Registry

Azure Container Registry stores the container images deployed to AKS.

The AKS kubelet identity is assigned the `AcrPull` role, allowing cluster nodes to retrieve private images.

This avoids the need to enable the ACR admin account for cluster image pulls.

### Grafana identity permissions

Azure Managed Grafana uses a system-assigned managed identity to access monitoring resources.

The identity has the following monitoring permissions:

| Role | Scope |
|---|---|
| Monitoring Data Reader | Azure Monitor workspace |
| Monitoring Reader | Log Analytics workspace |

These permissions allow Grafana to query the metrics and logs required by its dashboards.

### Screenshot 07 — Managed identity and workload identity

![Screenshot 07 - Managed identity and workload identity](screenshot/07-managed-identity-workload-identity.png)

*Capture the managed identity, federated credential or AKS OIDC configuration that demonstrates workload identity integration.*

### Screenshot 08 — Key Vault secrets integration

![Screenshot 08 - Key Vault secrets integration](screenshot/08-key-vault-secrets-integration.png)

*Capture the Key Vault configuration and AKS Secrets Provider integration. Do not expose secret values.*

---

## 8. Ecommerce Microservices Application

The ecommerce microservices application serves as the workload running on the Kubernetes platform.

It validates application deployment, internal service communication, database connectivity and application-level monitoring.

The application is built using Node.js and Express and deployed into the `development` namespace through the `ecommerce-dev` Helm release.

### Microservices architecture

| Service | Port | Responsibility |
|---|---:|---|
| Products | 3000 | Product catalogue operations |
| Cart | 3001 | Shopping cart operations |
| Order | 3002 | Order processing |
| Payment | 3003 | Payment processing |
| Checkout | 3004 | Checkout orchestration |

### Service communication

Checkout acts as the orchestration service for the purchase workflow.

It communicates with:

- Products service.
- Cart service.
- Order service.
- Payment service.

The payment service is called through the checkout workflow.

```mermaid
flowchart TB
    CLIENT["Client"]
    CHECKOUT["Checkout Service"]
    PRODUCTS["Products Service"]
    CART["Cart Service"]
    ORDER["Order Service"]
    PAYMENT["Payment Service"]
    DB["Azure PostgreSQL Flexible Server"]

    CLIENT --> CHECKOUT
    CHECKOUT --> PRODUCTS
    CHECKOUT --> CART
    CHECKOUT --> ORDER
    CHECKOUT --> PAYMENT

    PRODUCTS --> DB
    CART --> DB
    ORDER --> DB
    PAYMENT --> DB
```

### Database integration

The microservices use Azure Database for PostgreSQL Flexible Server for persistent data storage.

The database is accessed through the private network configuration.

Database credentials are stored in Azure Key Vault and supplied to the application through the Kubernetes secrets integration.

### Kubernetes deployment

Helm manages the ecommerce application release and its Kubernetes resources.

The application runs through Kubernetes Deployments and Services in the `development` namespace.

The deployment includes health probes, workload configuration and autoscaling for selected services.

### Screenshot 09 — Ecommerce microservices running on AKS

![Screenshot 09 - Ecommerce microservices running on AKS](screenshot/09-ecommerce-microservices-running.png)

*Capture the five microservices running successfully in the development namespace.*

### Screenshot 10 — Application ingress and TLS

![Screenshot 10 - Application ingress and TLS](screenshot/10-ingress-tls-certificates.png)

*Capture the Ingress resource, F5 NGINX controller status and successfully issued TLS certificate.*

---

## 9. Ingress and TLS

The platform uses F5 NGINX Ingress Controller to manage external HTTP and HTTPS access to application services.

cert-manager manages TLS certificate lifecycle through an ACME issuer using Let's Encrypt.

### Ingress traffic flow

```mermaid
flowchart LR
    CLIENT["External Client"]
    DNS["Application DNS"]
    PUBLIC["Ingress Public Endpoint"]
    NGINX["F5 NGINX Ingress Controller"]
    INGRESS["Kubernetes Ingress Resource"]
    SERVICE["Kubernetes Service"]
    POD["Application Pod"]

    CLIENT --> DNS
    DNS --> PUBLIC
    PUBLIC --> NGINX
    NGINX --> INGRESS
    INGRESS --> SERVICE
    SERVICE --> POD
```

The ingress controller receives external requests and routes them to the appropriate Kubernetes Services according to the Ingress configuration.

TLS certificates are managed through cert-manager and the ACME certificate authority workflow.

---

## 10. Kubernetes Logging and Log Analytics

### Azure Monitor Container Insights

Container Insights provides Kubernetes operational visibility by collecting selected cluster data and sending it to Azure Log Analytics.

The Log Analytics workspace is:

`aks-log-analytics`

The collection architecture uses a Data Collection Endpoint, Data Collection Rule and cluster association.

### Collected Kubernetes data

The project collects the following Kubernetes data streams:

| Stream | Log Analytics table | Purpose |
|---|---|---|
| `Microsoft-ContainerLogV2` | `ContainerLogV2` | Container stdout and stderr logs |
| `Microsoft-KubeEvents` | `KubeEvents` | Kubernetes events |
| `Microsoft-KubePodInventory` | `KubePodInventory` | Pod inventory |
| `Microsoft-KubeNodeInventory` | `KubeNodeInventory` | Node inventory |

The collection configuration uses a one-minute collection interval and namespace filtering to control the collected data.

### Logging architecture

```mermaid
flowchart LR
    LOG["Container Logs"]
    EVENTS["Kubernetes Events"]
    PODS["Pod Inventory"]
    NODES["Node Inventory"]

    EXT["Container Insights Extension"]
    DCR["Data Collection Rule"]
    LAW["Log Analytics Workspace"]

    LOG --> EXT
    EVENTS --> EXT
    PODS --> EXT
    NODES --> EXT
    EXT --> DCR
    DCR --> LAW
```

### KQL operational queries

**Recent container logs**

```kusto
ContainerLogV2
| where TimeGenerated > ago(1h)
| project TimeGenerated, PodNamespace, PodName, ContainerName, LogMessage
| order by TimeGenerated desc
```

**Kubernetes warning events**

```kusto
KubeEvents
| where TimeGenerated > ago(24h)
| where Type =~ "Warning"
| project TimeGenerated, Namespace, Name, Reason, Message
| order by TimeGenerated desc
```

**Pod inventory**

```kusto
KubePodInventory
| where TimeGenerated > ago(1h)
| summarize arg_max(TimeGenerated, *) by Namespace, PodName
| project TimeGenerated, Namespace, PodName, PodStatus, Computer
| order by Namespace asc, PodName asc
```

**Node inventory**

```kusto
KubeNodeInventory
| where TimeGenerated > ago(1h)
| summarize arg_max(TimeGenerated, *) by Computer
| project TimeGenerated, Computer, Status
| order by Computer asc
```

These queries support troubleshooting of container output, Kubernetes events, pod states and node inventory.

### Screenshot 11 — Container Insights and Log Analytics

![Screenshot 11 - Container Insights and Log Analytics](screenshot/11-container-insights-log-analytics.png)

*Capture Log Analytics query results showing collected Kubernetes container logs and events.*

---

## 11. Azure Monitor Managed Prometheus

### Overview

Azure Monitor Managed Prometheus provides time-series metrics collection for Kubernetes monitoring.

The platform sends Prometheus metrics to the Azure Monitor workspace:

`aks-monitor-workspace`

The metrics are queried using PromQL and visualized in Azure Managed Grafana.

### Metrics architecture

```mermaid
flowchart LR
    AKS["AKS Metrics"]
    DCE["Data Collection Endpoint"]
    DCR["Prometheus Data Collection Rule"]
    AMW["Azure Monitor Workspace"]
    GRAF["Azure Managed Grafana"]
    ALERT["Prometheus Alert Rules"]

    AKS --> DCE
    DCE --> DCR
    DCR --> AMW
    AMW --> GRAF
    AMW --> ALERT
```

### PromQL examples

**Deployment replica mismatch**

```promql
kube_deployment_spec_replicas{
  namespace="development"
}
>
kube_deployment_status_replicas_available{
  namespace="development"
}
```

**Container restart increase**

```promql
increase(
  kube_pod_container_status_restarts_total{
    namespace="development"
  }[5m]
)
```

**CPU throttling ratio**

```promql
sum by (namespace, pod, container) (
  rate(container_cpu_cfs_throttled_periods_total{
    namespace="development"
  }[5m])
)
/
sum by (namespace, pod, container) (
  rate(container_cpu_cfs_periods_total{
    namespace="development"
  }[5m])
)
```

These metrics help identify deployment availability issues, container restarts and CPU throttling.

### Screenshot 12 — Managed Prometheus metrics

![Screenshot 12 - Managed Prometheus metrics](screenshot/12-managed-prometheus-metrics.png)

*Capture a successful Prometheus query showing Kubernetes metrics from the development namespace.*

---

## 12. Application Insights and Application Observability

### Overview

Kubernetes metrics and logs provide visibility into infrastructure and workload health. Application Insights provides application-level visibility into request volume, latency, dependency calls and exceptions.

The project uses workspace-based Application Insights integrated with Log Analytics.

Node.js microservices are instrumented using the Azure Monitor OpenTelemetry package.

### Application instrumentation

The services initialize Azure Monitor OpenTelemetry during application startup.

The instrumentation reads the following environment variable:

```text
APPLICATIONINSIGHTS_CONNECTION_STRING
```

The Application Insights connection string is stored in Azure Key Vault and made available to the application through the Kubernetes secrets integration.

Each microservice uses its own telemetry service name.

Example:

```text
OTEL_SERVICE_NAME=products-service
OTEL_RESOURCE_ATTRIBUTES=service.namespace=ecommerce
```

This allows telemetry to be filtered and analyzed by service.

### Application telemetry signals

| Signal | Description | Application Insights table |
|---|---|---|
| Requests | Incoming HTTP requests, status codes and duration | `AppRequests` |
| Dependencies | Calls to other services and external dependencies | `AppDependencies` |
| Exceptions | Application exceptions | `AppExceptions` |
| Availability | Availability test results | `AppAvailabilityResults` |

### Application telemetry flow

```mermaid
flowchart TB
    CLIENT["Client Request"]
    CHECKOUT["Checkout Service"]
    PRODUCTS["Products Service"]
    CART["Cart Service"]
    ORDER["Order Service"]
    PAYMENT["Payment Service"]

    AI["Application Insights"]
    LAW["Log Analytics Workspace"]
    GRAF["Grafana Application Dashboard"]
    ALERT["KQL Alert Rules"]

    CLIENT --> CHECKOUT
    CHECKOUT --> PRODUCTS
    CHECKOUT --> CART
    CHECKOUT --> ORDER
    CHECKOUT --> PAYMENT

    PRODUCTS --> AI
    CART --> AI
    ORDER --> AI
    PAYMENT --> AI
    CHECKOUT --> AI

    AI --> LAW
    LAW --> GRAF
    LAW --> ALERT
```

### KQL application queries

**Request volume**

```kusto
AppRequests
| where TimeGenerated > ago(1h)
| summarize Requests = count()
  by bin(TimeGenerated, 5m), AppRoleName
| order by TimeGenerated asc
```

**95th percentile request duration**

```kusto
AppRequests
| where TimeGenerated > ago(1h)
| summarize P95DurationMs = percentile(DurationMs, 95)
  by bin(TimeGenerated, 5m), AppRoleName
| order by TimeGenerated asc
```

**HTTP 5xx requests**

```kusto
AppRequests
| where TimeGenerated > ago(1h)
| where toint(ResultCode) between (500 .. 599)
| summarize FailedRequests = count()
  by AppRoleName, bin(TimeGenerated, 5m)
```

**Failed dependencies**

```kusto
AppDependencies
| where TimeGenerated > ago(1h)
| where Success == false
| summarize FailedDependencies = count()
  by AppRoleName, Target, bin(TimeGenerated, 5m)
```

**Application exceptions**

```kusto
AppExceptions
| where TimeGenerated > ago(1h)
| summarize ExceptionCount = count()
  by AppRoleName, ProblemId
| order by ExceptionCount desc
```

Application telemetry allows application-level failures and performance degradation to be investigated alongside Kubernetes resource and workload conditions.

### Screenshot 13 — Application Insights telemetry

![Screenshot 13 - Application Insights telemetry](screenshot/13-application-insights-telemetry.png)

*Capture Application Insights showing request, dependency and exception telemetry from the ecommerce services.*

---

## 13. Azure Managed Grafana

### Overview

Azure Managed Grafana provides a unified visualization layer for Kubernetes metrics, operational logs and application performance telemetry.

The Grafana instance is provisioned through Terraform and uses a system-assigned managed identity to access Azure Monitor data sources.

### Data sources

| Data source | Backend | Purpose |
|---|---|---|
| Managed Prometheus | Azure Monitor workspace | Kubernetes metrics and PromQL |
| Azure Monitor | Log Analytics and Azure Monitor | KQL queries, logs and application telemetry |

### Dashboard organization

The Grafana configuration contains two folders:

- `AKS Operations`
- `Ecommerce Application Monitoring`

### AKS Operations dashboard

**Dashboard title:** `AKS - Development - Workload Operations`

**Dashboard UID:** `aks-development-workloads`

The dashboard contains eight panels and refreshes every 30 seconds.

It focuses on the development namespace and provides visibility into Kubernetes workload and cluster behaviour.

Operational areas include:

- Kubernetes node health.
- Application pod status.
- Pod readiness.
- Desired and available deployment replicas.
- Container restarts.
- Workload resource utilization.

### Ecommerce Application Performance dashboard

**Dashboard title:** `Ecommerce - Application Performance`

**Dashboard UID:** `ecommerce-app-performance`

The dashboard contains ten panels and refreshes every 30 seconds.

It uses Application Insights and Log Analytics data to visualize:

- Request volume.
- 95th percentile request latency.
- HTTP 4xx responses.
- HTTP 5xx responses.
- Application exceptions.
- Dependency performance.
- Dependency failures.
- Average latency.
- Application failure rate.

### Why two dashboards?

The AKS dashboard focuses on infrastructure and Kubernetes workload health.

The ecommerce dashboard focuses on application behaviour and user-facing performance.

Together, they provide the platform and application context needed for operational troubleshooting.

### Screenshot 14 — AKS Operations Grafana dashboard

![Screenshot 14 - AKS Operations Grafana dashboard](screenshot/14-aks-operations-grafana-dashboard-1.png)
![Screenshot 14 - AKS Operations Grafana dashboard](screenshot/14-aks-operations-grafana-dashboard-2.png)
![Screenshot 14 - AKS Operations Grafana dashboard](screenshot/14-aks-operations-grafana-dashboard-3.png)
![Screenshot 14 - AKS Operations Grafana dashboard](screenshot/14-aks-operations-grafana-dashboard-4.png)

*Capture the complete AKS Operations dashboard, showing the Kubernetes health and workload panels.*

### Screenshot 15 — Ecommerce Application Performance dashboard

![Screenshot 15 - Ecommerce Application Performance dashboard](screenshot/15-ecommerce-application-performance-dashboard-1.png)
![Screenshot 15 - Ecommerce Application Performance dashboard](screenshot/15-ecommerce-application-performance-dashboard-2.png)

*Capture the application dashboard showing request volume, latency, errors and dependency performance.*

---

## 14. Monitoring and Alerting

### Alerting architecture

The platform uses two monitoring approaches:

1. Prometheus alert rules for Kubernetes metrics.
2. KQL scheduled query rules for application and availability telemetry.

Azure Monitor Action Groups provide notification routing.

```mermaid
flowchart LR
    PROM["Managed Prometheus"]
    PR["Prometheus Rule Group"]
    LAW["Log Analytics"]
    KQL["KQL Scheduled Query Rules"]
    AG["Azure Monitor Action Group"]
    EMAIL["Email Notification"]

    PROM --> PR
    LAW --> KQL
    PR --> AG
    KQL --> AG
    AG --> EMAIL
```

### Kubernetes Prometheus alerts

The platform defines six Kubernetes alert rules.

| Alert | Purpose | Configured condition |
|---|---|---|
| `KubernetesNodeNotReady` | Detects a node that is not Ready | 5-minute condition |
| `KubernetesPodCrashLooping` | Detects containers in CrashLoopBackOff | 5-minute condition |
| `KubernetesDeploymentReplicasMismatch` | Detects unavailable deployment replicas | 5-minute condition |
| `KubernetesExcessivePodRestarts` | Detects excessive container restarts | More than 3 restarts over 5 minutes |
| `KubernetesHighCPUThrottling` | Detects high CPU throttling | Above 25% |
| `KubernetesPodNotReady` | Detects pods in Pending or Unknown states | 10-minute condition |

The Prometheus rule group evaluates rules at a one-minute interval.

### Application KQL alerts

The application monitoring configuration includes the following alert rules:

| Alert | Purpose | Threshold |
|---|---|---:|
| Ecommerce - High HTTP 5xx Errors | Detects elevated server-side HTTP errors | More than 5 |
| Ecommerce - High Request Latency | Detects elevated p95 request duration | More than 2,000 ms |
| Ecommerce - High Availability | Detects a reduction in successful request percentage | Below 95% |
| Ecommerce - Dependency Failures | Detects failed application dependencies | 3 or more |

The scheduled query rules use Log Analytics and Application Insights telemetry to identify application-level problems.

### Azure Monitor Action Group

The Action Group provides the notification destination for monitoring alerts.

The configured email receiver allows alert notifications to be delivered to the operations notification channel.

### Alert lifecycle

The monitoring workflow follows this process:

1. A Kubernetes metric or application signal crosses its configured threshold.
2. The Prometheus or KQL rule evaluates the condition.
3. Azure Monitor generates an alert.
4. The Action Group routes the notification.
5. The issue is investigated using Grafana, Log Analytics, PromQL and KQL.
6. Recovery is monitored and the alert resolves.

Controlled workload testing was used to validate monitoring behaviour, including generating a Kubernetes workload failure condition and observing the corresponding alert.

### Screenshot 16 — Azure Monitor alert rules and Action Group

![Screenshot 16 - Azure Monitor alert rules and Action Group](screenshot/16-azure-monitor-alert-rules-action-group.png)

*Capture the configured Prometheus or KQL alert rules and the Action Group notification configuration. Do not expose personal email addresses.*

### Screenshot 17 — Alert firing and validation

![Screenshot 17 - Alert firing and validation](screenshot/17-alert-firing-validation-1.png)
![Screenshot 17 - Alert firing and validation](screenshot/17-alert-firing-validation-2.png)
![Screenshot 17 - Alert firing and validation](screenshot/17-alert-firing-validation-3.png)
![Screenshot 17 - Alert firing and validation](screenshot/17-alert-firing-validation-4.png)
![Screenshot 17 - Alert firing and validation](screenshot/17-alert-firing-validation-5.png)
![Screenshot 17 - Alert firing and validation](screenshot/17-alert-firing-validation-6.png)
![Screenshot 17 - Alert firing and validation](screenshot/17-alert-firing-validation-7.png)
![Screenshot 17 - Alert firing and validation](screenshot/17-alert-firing-validation-8.png)
![Screenshot 17 - Alert firing and validation](screenshot/17-alert-firing-validation-9.png)
![Screenshot 17 - Alert firing and validation](screenshot/17-alert-firing-validation-10.png)
![Screenshot 17 - Alert firing and validation](screenshot/17-alert-firing-validation-11.png)
![Screenshot 17 - Alert firing and validation](screenshot/17-alert-firing-validation-12.png)
![Screenshot 17 - Alert firing and validation](screenshot/17-alert-firing-validation-13.png)
![Screenshot 17 - Alert firing and validation](screenshot/17-alert-firing-validation-14.png)

*Capture an actual alert firing during controlled testing, with its condition and status visible.*

---

## 15. Operational Validation

The infrastructure and application were deployed and tested during implementation.

Validation covered Azure infrastructure, AKS cluster health, workload deployment, database connectivity, telemetry collection, Grafana visualization and alerting.

### Azure infrastructure validation

Check the resource group:

```bash
az group show \
  --name rg-aks-kubernetes-development
```

Inspect the AKS cluster:

```bash
az aks show \
  --resource-group rg-aks-kubernetes-development \
  --name aks-kubernetes-development
```

List the container registries:

```bash
az acr list \
  --resource-group rg-aks-kubernetes-development \
  --output table
```

### Kubernetes validation

Check cluster nodes:

```bash
kubectl get nodes -o wide
```

Check namespaces:

```bash
kubectl get namespaces
```

Check workloads:

```bash
kubectl get pods -A
```

Check application deployments:

```bash
kubectl get deployments -n development
```

Check services:

```bash
kubectl get services -n development
```

Check autoscaling and disruption budgets:

```bash
kubectl get hpa,pdb -n development
```

Check ingress resources:

```bash
kubectl get ingress -A
```

### Container Insights validation

Container logs:

```kusto
ContainerLogV2
| where TimeGenerated > ago(30m)
| take 20
```

Kubernetes events:

```kusto
KubeEvents
| where TimeGenerated > ago(24h)
| take 20
```

Pod inventory:

```kusto
KubePodInventory
| where TimeGenerated > ago(30m)
| take 20
```

Node inventory:

```kusto
KubeNodeInventory
| where TimeGenerated > ago(30m)
| take 20
```

### Application Insights validation

Application requests were generated against the deployed services and the resulting telemetry was inspected in Application Insights and Log Analytics.

The validation covered:

- Incoming HTTP request records.
- Request duration.
- HTTP response codes.
- Dependency telemetry.
- Application exceptions.
- Service-level telemetry attributes.

### Prometheus and Grafana validation

Prometheus metrics were queried to inspect Kubernetes workload behaviour.

Grafana dashboards were used to visualize Kubernetes and application performance information.

### Alert validation

Controlled workload testing was performed to validate the monitoring workflow and confirm that Kubernetes workload conditions could be detected through the configured alerting system.

### Screenshot 18 — End-to-end platform validation

![Screenshot 18 - End-to-end platform validation](screenshot/18-end-to-end-platform-validation.png)

*Capture a final validation view showing the running application and healthy Kubernetes workloads, or a successful end-to-end application request.*

---

## 16. Engineering Decisions and Lessons Learned

### 16.1 Modular Terraform architecture

Reusable Terraform modules separate infrastructure implementation from environment configuration.

This improves maintainability, consistency and the ability to reuse infrastructure components across environments.

### 16.2 Separate system and user node pools

Separating system and application workloads provides a clearer scheduling boundary.

It also allows application capacity to scale independently from Kubernetes system components.

### 16.3 Azure CNI Overlay and Calico

Azure CNI Overlay helps manage VNet address consumption as pod counts increase.

Calico provides Kubernetes network-policy capabilities for controlling workload communication.

### 16.4 Managed identity and workload identity

Managed identities and OIDC federation remove the need to distribute long-lived Azure credentials to workloads.

This supports a more secure authentication model and allows access to Azure resources to be controlled through role assignments.

### 16.5 Private database connectivity

Using a delegated subnet and private DNS for PostgreSQL keeps database connectivity within the virtual network.

This reduces exposure compared with relying on a public database endpoint.

### 16.6 Separate logs and metrics

Prometheus and Log Analytics serve different observability purposes.

| Capability | Technology |
|---|---|
| Time-series metrics | Managed Prometheus |
| Metrics queries | PromQL |
| Container logs | Log Analytics |
| Kubernetes events | Log Analytics |
| Kubernetes inventory | Log Analytics |
| Log queries | KQL |

This separation provides appropriate tools for investigating different types of operational signals.

### 16.7 Infrastructure and application observability

Kubernetes metrics alone cannot explain all application performance problems.

Application Insights adds request, dependency and exception telemetry, allowing application symptoms to be investigated alongside pod and node behaviour.

### 16.8 Dashboards and alerts as code

Managing Grafana dashboards, folders and alert resources through Terraform makes monitoring configuration versionable and repeatable.

### 16.9 Health probes

Startup, readiness and liveness probes have different purposes.

Configuring them according to application initialization and runtime behaviour improves deployment stability and prevents premature restarts or traffic routing.

---

## 17. Security and Repository Best Practices

The following practices support secure operation and responsible publication of the project:

- Do not commit credentials, passwords, tokens or connection strings.
- Do not commit Terraform state files or state backups.
- Keep sensitive `terraform.tfvars` files out of source control.
- Supply provider and Grafana authentication values securely.
- Review Git history for previously committed secrets.
- Redact subscription, tenant and personal information from screenshots where appropriate.
- Use least-privilege role assignments for managed identities.
- Keep Key Vault as the source for application secrets.
- Review Kubernetes service accounts, pod security contexts and network policies.

---

## 18. Project Outcome

The project delivers an Azure Kubernetes platform that combines infrastructure automation, secure workload integration, private application dependencies and operational observability.

The infrastructure was provisioned and tested using Terraform. The ecommerce microservices application was deployed and successfully ran on AKS.

The implementation demonstrates practical experience with:

- Designing and provisioning Azure infrastructure using reusable Terraform modules.
- Building an AKS platform with separate system and application node pools.
- Configuring Azure networking and private database connectivity.
- Integrating Azure Container Registry with AKS.
- Configuring managed identities, OIDC federation and workload identity.
- Integrating Azure Key Vault with Kubernetes workloads.
- Deploying a multi-service application using Helm.
- Configuring F5 NGINX Ingress Controller and certificate management.
- Collecting Kubernetes logs, events and inventory through Container Insights.
- Collecting Kubernetes metrics through Azure Monitor Managed Prometheus.
- Instrumenting Node.js applications with Application Insights.
- Building operational and application dashboards in Azure Managed Grafana.
- Creating Prometheus and KQL alert rules.
- Routing monitoring notifications through Azure Monitor Action Groups.
- Troubleshooting infrastructure, Kubernetes workloads and application telemetry.

### Portfolio Summary

Designed, provisioned and tested an enterprise-style Azure Kubernetes platform using Terraform, AKS, Azure networking, managed identities, workload identity, Key Vault, Azure Container Registry and private PostgreSQL connectivity.

Deployed and successfully ran an ecommerce microservices application on AKS, then integrated Azure Monitor Container Insights, Log Analytics, Managed Prometheus, Application Insights and Azure Managed Grafana to provide centralized Kubernetes monitoring, application performance visibility, operational dashboards and automated alerting.

The project demonstrates end-to-end Azure platform engineering across infrastructure provisioning, Kubernetes operations, security, observability and reliability engineering.