# Engineering Decision Records

## Enterprise Azure Kubernetes Platform: Infrastructure, Observability & Reliability Engineering

## 1. Purpose

This document records the major architectural, infrastructure, security, application deployment, and observability decisions made while building the Azure Kubernetes platform.

The purpose is to explain the reasoning behind the implementation rather than simply list the technologies used.

It covers:

- The architectural choices.
- The alternatives considered.
- Why a particular approach was selected.
- The advantages and disadvantages of the selected approach.
- The operational implications and trade-offs.

These decisions reflect the requirements and scope of this development platform. They are not intended to represent universal choices for every Azure environment.

---

## 2. Infrastructure as Code

### DEC-001: Use Terraform for Azure infrastructure provisioning

**Decision**

Terraform was selected as the Infrastructure as Code tool for provisioning and managing Azure infrastructure.

**Alternatives considered**

- Azure Bicep.
- ARM templates.
- Manual provisioning through Azure Portal.

**Why Terraform was selected**

Terraform provides a declarative approach to infrastructure provisioning and supports reusable modules.

It allows infrastructure to be represented as version-controlled configuration, making deployments repeatable and infrastructure changes reviewable.

The module structure also separates resource responsibilities, allowing components such as networking, identity, Key Vault, and AKS to be managed independently.

**Trade-offs**

Advantages:
- Reusable infrastructure modules.
- Consistent deployments.
- Version-controlled infrastructure configuration.
- Terraform plan provides visibility into proposed changes.
- Supports infrastructure lifecycle management.

Disadvantages:
- Terraform state must be securely stored and managed.
- Provider upgrades can introduce configuration changes.
- Some Azure features may require AzAPI when AzureRM support is not yet available.

**Outcome**

Terraform provides the foundation for repeatable infrastructure deployment and platform maintenance.

---

### DEC-002: Use reusable Terraform modules

**Decision**

Infrastructure resources are organized into reusable Terraform modules rather than placing all resource definitions into one large configuration.

**Alternatives considered**

- One large Terraform configuration.
- Separate independent Terraform configurations for every Azure resource.
- Reusable Terraform modules.

**Why this approach was selected**

Modules group related resources into logical components.

For example, the network module manages the networking resources, while the AKS module manages the Kubernetes infrastructure.

This improves maintainability and makes the infrastructure easier to understand and extend.

**Trade-offs**

Advantages:
- Clear separation of responsibilities.
- Reusability.
- Easier maintenance.
- Reduced duplication.

Disadvantages:
- Requires careful input and output design.
- Module dependencies must be managed.
- Excessive module fragmentation can make infrastructure harder to follow.

**Outcome**

The project uses modular Terraform infrastructure organized around platform responsibilities.

---

### DEC-003: Separate Terraform state for core infrastructure and Grafana

**Decision**

The core Kubernetes platform and Grafana infrastructure use separate Terraform state keys.

**Alternatives considered**

- One Terraform state for every resource.
- Separate state for every individual Azure service.
- Separate state for major infrastructure boundaries.

**Why this approach was selected**

Grafana has its own infrastructure lifecycle and monitoring configuration.

Separating its state from the core platform state reduces unnecessary coupling between the two deployment areas.

A Grafana change does not need to involve the complete core infrastructure state.

**Trade-offs**

Advantages:
- Smaller deployment boundaries.
- Independent lifecycle management.
- Reduced impact from unrelated changes.

Disadvantages:
- Dependencies between state configurations must be managed.
- Shared outputs may require remote state or explicit configuration.
- More than one state must be maintained.

**Outcome**

The project maintains separate state for core infrastructure and Grafana.

---

## 3. Azure Networking

### DEC-004: Use a dedicated Azure Virtual Network

**Decision**

The platform uses a dedicated VNet with the address space `10.10.0.0/16`.

**Alternatives considered**

- Deploying services without a dedicated network design.
- Using an existing shared VNet.
- Creating a dedicated VNet for the platform.

**Why this approach was selected**

A dedicated VNet provides a clear network boundary for the platform.

It allows AKS and PostgreSQL to use separate subnets and supports private connectivity between services.

It also creates a foundation for future network security controls and additional platform services.

**Trade-offs**

Advantages:
- Network isolation.
- Predictable address allocation.
- Easier network planning.
- Supports private service connectivity.

Disadvantages:
- Requires IP address planning.
- Peering and connectivity become additional considerations when connecting other networks.
- Address allocation must account for future growth.

**Outcome**

A dedicated VNet provides the network foundation for the AKS platform.

---

### DEC-005: Use Azure CNI Overlay for AKS networking

**Decision**

Azure CNI Overlay was selected for Kubernetes networking.

**Alternatives considered**

- Azure CNI Pod Subnet.
- Azure CNI Overlay.
- Kubenet.

**Why this approach was selected**

Azure CNI Overlay separates pod IP addressing from the VNet's node subnet address allocation.

This reduces the requirement to allocate a large number of VNet addresses directly to Kubernetes pods.

It provides a practical approach for a cluster hosting multiple workloads while preserving Azure VNet integration for node networking.

**Trade-offs**

Advantages:
- More efficient use of VNet IP address space.
- Pod addressing is separated from node subnet addressing.
- Supports Azure networking integration.

Disadvantages:
- Pod IPs are not directly allocated from the VNet subnet.
- Network behavior differs from direct VNet pod addressing.
- Network policy and routing behavior must be understood when troubleshooting connectivity.

**Outcome**

Azure CNI Overlay provides the cluster networking model.

---

### DEC-006: Use Calico for Kubernetes network policies

**Decision**

Calico was selected as the Kubernetes network policy implementation.

**Alternatives considered**

- Azure Network Policy.
- Calico.
- No network policy implementation.

**Why this approach was selected**

Calico provides Kubernetes network policy capabilities that can be used to control communication between workloads.

It supports a more controlled network environment than relying only on Kubernetes Services and namespace organization.

**Trade-offs**

Advantages:
- Kubernetes-native network policy resources.
- Workload communication control.
- Supports network segmentation.

Disadvantages:
- Policies require careful design.
- Incorrect rules can interrupt legitimate application communication.
- Policy troubleshooting introduces another operational responsibility.

**Outcome**

Calico provides network policy enforcement capabilities for the cluster.

---

### DEC-007: Separate AKS and PostgreSQL into different subnets

**Decision**

The AKS nodes and PostgreSQL Flexible Server use separate subnets.

| Component | Subnet |
|---|---|
| AKS | `10.10.0.0/20` |
| PostgreSQL | `10.10.16.0/24` |

**Alternatives considered**

- Placing all resources into one subnet.
- Using separate subnets for different infrastructure services.

**Why this approach was selected**

AKS and PostgreSQL have different networking requirements.

PostgreSQL Flexible Server with private networking requires a delegated subnet. Separating it from the AKS subnet provides a clearer network boundary and supports the service's networking requirements.

**Trade-offs**

Advantages:
- Clear separation of network responsibilities.
- Supports PostgreSQL delegated subnet requirements.
- Easier network management.

Disadvantages:
- Requires more address planning.
- Connectivity and DNS must be configured correctly.

**Outcome**

AKS and PostgreSQL have dedicated subnet boundaries.

---

### DEC-008: Use private connectivity for PostgreSQL

**Decision**

PostgreSQL Flexible Server is deployed with private networking and public network access disabled.

**Alternatives considered**

- Public database endpoint with firewall restrictions.
- Private networking through VNet integration.

**Why this approach was selected**

The database is consumed by workloads running inside the Azure platform.

Exposing a database endpoint publicly would introduce an unnecessary external access path.

Private connectivity keeps database access within the connected Azure network.

**Trade-offs**

Advantages:
- Reduced public exposure.
- Private network communication.
- Better alignment with internal application architecture.

Disadvantages: 
- Connectivity troubleshooting requires network and DNS knowledge.
- External administration requires an appropriate private network path.
- Private DNS configuration becomes important.

**Outcome**

The database is accessed through private network connectivity.

---

## 4. Kubernetes Platform Architecture

### DEC-009: Use Azure Kubernetes Service

**Decision**

AKS was selected as the container orchestration platform.

**Alternatives considered**

- Azure Container Apps.
- Self-managed Kubernetes on virtual machines.
- Azure Kubernetes Service.

**Why AKS was selected**

The project focuses on Kubernetes platform engineering, including cluster operations, node pools, workload management, ingress, autoscaling, security, and observability.

AKS provides a managed Kubernetes control plane while allowing control over the worker node configuration and Kubernetes workloads.

**Trade-offs**

Advantages:
- Managed Kubernetes control plane.
- Kubernetes ecosystem compatibility.
- Node pool management.
- Integration with Azure identity and monitoring services.

Disadvantages**
- Requires Kubernetes operational knowledge.
- Worker node capacity and cost must be managed.
- Cluster networking, upgrades, and workload reliability remain platform responsibilities.

**Outcome**

AKS provides the central workload orchestration platform.

---

### DEC-010: Separate system and user node pools

**Decision**

The AKS cluster uses separate system and user node pools.

**Alternatives considered**

- One node pool for all workloads.
- Dedicated system and application node pools.

**Why this approach was selected**

System components and application workloads have different responsibilities.

Separating them provides better workload organization and reduces competition between application pods and critical cluster components.

**Trade-offs**

Advantages:
- Workload separation.
- Better capacity management.
- Independent scaling of application capacity.
- More predictable resource allocation.

Disadvantages**
- Additional node pool management.
- System and user pool capacity must both be considered.
- Separate pools can increase baseline infrastructure cost.

**Outcome**

The cluster uses a system node pool and a user node pool.

---

### DEC-011: Use a user node pool with cluster autoscaling

**Decision**

The user node pool is configured with autoscaling.

**Alternatives considered**

- Fixed node count.
- Manual node scaling.
- Cluster autoscaling.

**Why this approach was selected**

Application workload requirements can change.

Autoscaling allows the cluster to adjust user node capacity based on scheduling requirements instead of relying entirely on a manually maintained node count.

**Trade-offs**

Advantages:
- Better workload capacity flexibility.
- Reduces the need for manual node scaling.
- Supports changing application demand.

Disadvantages**
- Scaling is not instantaneous.
- Autoscaling depends on available Azure capacity and configuration.
- Poorly configured resource requests can affect scaling behavior.

**Outcome**

The user node pool can scale according to workload requirements.

---

### DEC-012: Use Kubernetes-native workload availability controls

**Decision**

The application uses readiness, liveness, and startup probes, Horizontal Pod Autoscaler, and Pod Disruption Budgets.

**Alternatives considered**

- Relying on application process status alone.
- Using Kubernetes workload health and availability mechanisms.

**Why this approach was selected**

A running container does not necessarily mean that an application is ready to receive traffic.

Kubernetes health probes provide different signals for startup, readiness, and application health.

HPA supports workload scaling, while PDB helps maintain minimum availability during voluntary disruptions.

**Trade-offs**

Advantages:
- Better workload health management.
- Automated replica scaling.
- More controlled voluntary disruptions.

Disadvantages**
- Incorrect probes can cause unnecessary restarts or traffic removal.
- HPA depends on metrics availability and correct resource requests.
- PDB does not protect against every form of failure.

**Outcome**

The application uses Kubernetes-native availability and scaling mechanisms.

---

### DEC-013: Use namespace-based workload organization

**Decision**

The ecommerce application is deployed into the `development` namespace.

**Alternatives considered**

- Deploying all workloads into the default namespace.
- Organizing workloads by application and environment.

**Why this approach was selected**

Namespaces provide a logical boundary for application resources and support environment-specific configuration, policy, and access management.

**Trade-offs**

Advantages:
- Clear workload organization.
- Easier resource management.
- Namespace-level policy configuration.

Disadvantages**
- Namespaces do not provide complete security isolation by themselves.
- Network policies and RBAC must be considered separately.

**Outcome**

The ecommerce workloads are organized in the `development` namespace.

---

### DEC-014: Use Pod Security Admission

**Decision**

The development namespace uses Pod Security Admission with audit, warn, and enforce settings.

| Mode | Policy |
|---|---|
| Audit | Restricted |
| Warn | Restricted |
| Enforce | Baseline |

**Alternatives considered**

- No namespace-level Pod Security Admission.
- Baseline enforcement.
- Restricted enforcement.

**Why this approach was selected**

The configuration provides a baseline enforcement level while enabling audit and warning visibility for restricted policy requirements.

This supports security improvement without immediately requiring every development workload to meet the stricter restricted profile.

**Trade-offs**

Advantages:
- Prevents workloads from violating baseline enforcement requirements.
- Identifies restricted-policy violations.
- Provides a path toward stronger workload hardening.

Disadvantages**
- Baseline is less restrictive than restricted enforcement.
- Audit and warning modes do not block non-compliant workloads.
- Workload compatibility must be assessed before increasing enforcement.

**Outcome**

Baseline is enforced while restricted policy violations are surfaced through audit and warning modes.

---

## 5. Identity and Secrets Management

### DEC-015: Use managed identities instead of embedded Azure credentials

**Decision**

Azure managed identities are used for AKS platform authentication to supported Azure services.

**Alternatives considered**

- Service principal credentials stored in configuration.
- Client secrets stored in Kubernetes Secrets.
- Managed identities.

**Why this approach was selected**

Managed identities remove the need to distribute long-lived Azure credentials to applications and infrastructure components.

Azure handles the underlying identity lifecycle.

**Trade-offs**

Advantages:
- Avoids embedded credentials.
- Integrates with Azure RBAC.
- Reduces credential management responsibilities.

Disadvantages**
- Role assignments must be configured correctly.
- Access depends on identity and resource scope configuration.
- Troubleshooting requires understanding Azure identity flows.

**Outcome**

The platform uses a user-assigned managed identity for Azure resource authentication.

---

### DEC-016: Use OIDC and Workload Identity for application authentication

**Decision**

AKS OIDC issuer and Azure Workload Identity are enabled.

**Alternatives considered**

- Static service principal credentials.
- Kubernetes Secrets containing Azure credentials.
- OIDC federation with Workload Identity.

**Why this approach was selected**

Workload Identity allows Kubernetes service accounts to be federated with Microsoft Entra ID.

This enables individual workloads to authenticate to Azure services without storing long-lived Azure credentials inside application containers.

**Trade-offs**

Advantages:
- Reduced credential exposure.
- Workload-specific identity.
- Integration with Azure RBAC.
- No need to distribute client secrets to workloads.

Disadvantages**
- Requires correct federated credential configuration.
- Kubernetes service account and Azure identity relationships must be maintained.
- Misconfigured audiences, subjects, or role assignments can prevent authentication.

**Outcome**

Application workloads use Workload Identity for supported Azure resource access.

---

### DEC-017: Use Azure Key Vault with the Secrets Store CSI Driver

**Decision**

Azure Key Vault is integrated with AKS through the Secrets Store CSI Driver and Azure Key Vault provider.

**Alternatives considered**

- Storing application secrets directly in Kubernetes Secrets.
- Injecting secrets through deployment configuration.
- Retrieving secrets from Azure Key Vault.

**Why this approach was selected**

Key Vault provides centralized secret management.

The CSI integration allows workloads to retrieve secrets from Key Vault without committing secret values to application configuration or source control.

**Trade-offs**

Advantages:
- Centralized secrets management.
- Workload Identity integration.
- Secret rotation support.
- Reduced duplication of sensitive values.

Disadvantages**
- Requires Key Vault permissions and identity configuration.
- Application startup can depend on successful secret retrieval.
- Rotation behavior must be considered by applications consuming the mounted values.

**Outcome**

Application secrets are retrieved through the Key Vault integration, with rotation enabled at a two-minute polling interval.

---

### DEC-018: Use Azure Container Registry with managed identity access

**Decision**

Azure Container Registry is used to store application container images, and AKS uses managed identity with `AcrPull` permission.

**Alternatives considered**

- Public container registry.
- Docker Hub.
- Azure Container Registry.

**Why this approach was selected**

ACR provides an Azure-native container registry integrated with AKS and Azure identity.

Using managed identity avoids storing registry credentials in Kubernetes deployment configuration.

**Trade-offs**

Advantages:
- Private image storage.
- Azure integration.
- Identity-based image pulling.
- Centralized container image management.

Disadvantages**
- Registry access requires correct role assignments.
- Registry availability affects image pulls.
- Image retention and lifecycle policies require management.

**Outcome**

The platform uses ACR for container image storage and identity-based image retrieval.

---

## 6. Application and Ingress Architecture

### DEC-019: Use independent microservices for the ecommerce application

**Decision**

The application is divided into products, cart, order, payment, and checkout services.

**Alternatives considered**

- A single monolithic application.
- Multiple independent microservices.

**Why this approach was selected**

The project requires a practical workload for demonstrating Kubernetes deployment, service discovery, application telemetry, and service-to-service communication.

Microservices provide separate deployment and operational boundaries.

The checkout service coordinates communication with the other application services.

**Trade-offs**

Advantages:
- Independent service deployment.
- Separate application responsibilities.
- Service-level telemetry.
- Demonstrates Kubernetes service discovery and application communication.

Disadvantages**
- More deployments and services to operate.
- Inter-service communication introduces network dependencies.
- Debugging transactions across multiple services is more complex.

**Outcome**

The ecommerce application is deployed as five independent services.

---

### DEC-020: Use Helm for Kubernetes application deployment

**Decision**

Helm is used to package and deploy the ecommerce application.

**Alternatives considered**

- Individual Kubernetes YAML manifests.
- Kustomize.
- Helm charts.

**Why this approach was selected**

Helm provides a structured way to manage application deployment configuration.

It supports repeatable deployments and environment-specific values without manually maintaining separate copies of every Kubernetes manifest.

**Trade-offs**

Advantages:
- Repeatable application deployment.
- Configuration through values.
- Release lifecycle management.
- Easier deployment of related Kubernetes resources.

Disadvantages**
- Chart configuration introduces another layer of abstraction.
- Chart upgrades require compatibility checks.
- Debugging rendered manifests may require Helm knowledge.

**Outcome**

The ecommerce application is deployed using the Helm release `ecommerce-dev`.

---

### DEC-021: Use F5 NGINX Ingress Controller

**Decision**

F5 NGINX Ingress Controller is used to manage external application ingress.

**Alternatives considered**

- Azure Application Gateway Ingress Controller.
- Azure Application Gateway for Containers.
- F5 NGINX Ingress Controller.
- Kubernetes ingress-nginx controller.

**Why this approach was selected**

The project uses an NGINX-based ingress architecture and requires centralized routing from external clients to Kubernetes services.

F5 NGINX Ingress Controller provides an ingress implementation that can be deployed and managed within the AKS cluster.

It also keeps the ingress implementation separate from the application microservices.

**Trade-offs**

Advantages:
- Centralized application routing.
- Kubernetes Ingress integration.
- Flexible ingress configuration.
- Portable NGINX-based architecture.

Disadvantages**
- Controller lifecycle and upgrades become platform responsibilities.
- Ingress availability and capacity must be monitored.
- Additional configuration is required for TLS and external access.

**Outcome**

F5 NGINX Ingress Controller manages external application traffic.

---

### DEC-022: Use cert-manager and Let's Encrypt for TLS certificates

**Decision**

cert-manager is used with Let's Encrypt to automate certificate issuance and renewal.

**Alternatives considered**

- Manually managed TLS certificates.
- Certificates issued and maintained outside Kubernetes.
- cert-manager with an ACME certificate authority.

**Why this approach was selected**

The application requires HTTPS access.

cert-manager automates the certificate lifecycle and integrates with Kubernetes resources.

Let's Encrypt provides publicly trusted certificates without requiring manual certificate issuance for each renewal.

**Trade-offs**

Advantages:
- Automated certificate lifecycle.
- Kubernetes-native configuration.
- Reduced manual certificate administration.

Disadvantages**
- Certificate issuance depends on successful domain validation.
- DNS and external reachability must be configured correctly.
- ACME rate limits and renewal failures must be considered.

**Outcome**

cert-manager manages certificates using a Let's Encrypt ClusterIssuer and HTTP-01 validation.

---

## 7. Database Architecture

### DEC-023: Use Azure Database for PostgreSQL Flexible Server

**Decision**

Azure Database for PostgreSQL Flexible Server is used as the relational database service.

**Alternatives considered**

- PostgreSQL running inside AKS.
- PostgreSQL hosted on an Azure virtual machine.
- Azure Database for PostgreSQL Flexible Server.

**Why this approach was selected**

The project focuses on Kubernetes platform operations rather than managing database infrastructure inside the cluster.

A managed PostgreSQL service provides database capabilities while reducing the operational responsibility for database host management.

It also allows the application platform and database lifecycle to be managed independently.

**Trade-offs**

Advantages:
- Managed database service.
- Independent database lifecycle.
- Private network integration.
- Avoids operating a database StatefulSet in AKS.

Disadvantages**
- Additional Azure service cost.
- Private networking and DNS configuration are required.
- Database availability and performance remain important application dependencies.

**Outcome**

The application uses PostgreSQL Flexible Server through private networking.

---

## 8. Observability Architecture

### DEC-024: Separate Kubernetes observability from application observability

**Decision**

The project uses Azure Monitor and Application Insights to monitor different layers of the platform.

**Alternatives considered**

- One monitoring tool for all telemetry.
- Separate Kubernetes and application monitoring capabilities.

**Why this approach was selected**

Kubernetes infrastructure and application workloads expose different types of telemetry.

Kubernetes monitoring requires visibility into nodes, pods, container logs, resource utilization, and cluster events.

Application monitoring requires visibility into HTTP requests, dependencies, exceptions, and application latency.

Using the appropriate Azure monitoring capabilities for each layer creates clearer operational boundaries.

**Trade-offs**

Advantages:
- Better separation of infrastructure and application telemetry.
- More appropriate query models for each data type.
- Clearer operational troubleshooting.

Disadvantages**
- Multiple monitoring services and data sources must be managed.
- Dashboard design must correlate information across layers.
- Monitoring costs must be considered.

**Outcome**

Container Insights and Managed Prometheus provide Kubernetes observability, while Application Insights provides application telemetry.

---

### DEC-025: Use Container Insights and Log Analytics for Kubernetes logs

**Decision**

Container Insights is used with Log Analytics for Kubernetes operational data.

**Alternatives considered**

- Self-managed logging stack.
- External logging platform.
- Azure Monitor Container Insights.

**Why this approach was selected**

The platform is deployed on Azure, so Azure Monitor provides an integrated way to collect and query Kubernetes operational data.

Log Analytics supports KQL queries for investigating container logs, Kubernetes events, and workload inventory.

**Trade-offs**

Advantages:
- Azure-native integration.
- Centralized log storage.
- KQL-based troubleshooting.
- Integration with Azure Monitor alerting.

Disadvantages**
- Data ingestion and retention can generate cost.
- Collection configuration must be managed.
- Query efficiency matters as data volume grows.

**Outcome**

Container Insights collects the selected Kubernetes data into the `aks-log-analytics` workspace.

---

### DEC-026: Use Managed Prometheus for Kubernetes metrics

**Decision**

Azure Monitor Managed Prometheus is used for Kubernetes metrics collection.

**Alternatives considered**

- Self-hosted Prometheus inside AKS.
- External managed Prometheus service.
- Azure Monitor Managed Prometheus.

**Why this approach was selected**

Managed Prometheus provides Prometheus-compatible metrics collection without requiring the project to operate its own Prometheus server and storage infrastructure.

It integrates with Azure Monitor Workspace and Azure Managed Grafana.

**Trade-offs**

Advantages:
- Managed metrics collection.
- PromQL compatibility.
- Azure-native integration.
- Reduced operational burden compared with self-hosted Prometheus.

Disadvantages**
- Managed service configuration still requires operational understanding.
- Data ingestion and retention have cost implications.
- Prometheus metric selection and cardinality must be managed.

**Outcome**

Managed Prometheus provides Kubernetes metrics through the `aks-monitor-workspace` Azure Monitor Workspace.

---

### DEC-027: Use OpenTelemetry with Application Insights for application monitoring

**Decision**

The Node.js microservices use `@azure/monitor-opentelemetry` and `useAzureMonitor` to send application telemetry to Application Insights.

**Alternatives considered**

- Application-specific logging only.
- Azure Monitor OpenTelemetry distribution.
- Self-managed OpenTelemetry Collector and backend.

**Why this approach was selected**

Application-level observability requires more than container logs.

OpenTelemetry instrumentation provides request, dependency, and exception telemetry that can be queried and correlated.

Application Insights provides an Azure-native destination for this telemetry.

**Trade-offs**

Advantages:
- Application request visibility.
- Dependency monitoring.
- Exception tracking.
- Standardized telemetry instrumentation.

Disadvantages**
- Instrumentation must be initialized correctly.
- Telemetry volume can affect monitoring cost.
- Service naming and resource attributes must be consistent.

**Outcome**

The ecommerce services use Azure Monitor OpenTelemetry instrumentation to send application telemetry to Application Insights.

---

### DEC-028: Use Azure Managed Grafana for visualization

**Decision**

Azure Managed Grafana is used to visualize Kubernetes and application monitoring data.

**Alternatives considered**

- Self-hosted Grafana inside AKS.
- Azure Managed Grafana.

**Why this approach was selected**

The platform already uses Azure Monitor and Managed Prometheus.

Azure Managed Grafana integrates with these data sources and reduces the need to operate a separate Grafana deployment inside the cluster.

**Trade-offs**

Advantages:
- Managed Grafana service.
- Azure identity integration.
- Centralized dashboards.
- Integration with Prometheus and Log Analytics.

Disadvantages**
- Managed service cost.
- Dashboard and data source permissions require configuration.
- Some Grafana administration remains the platform team's responsibility.

**Outcome**

Two dashboards are provided:

1. AKS - Development - Workload Operations.
2. Ecommerce - Application Performance.

---

### DEC-029: Use both Prometheus and Azure Monitor alerting

**Decision**

The platform uses Prometheus alert rules for Kubernetes metrics and Azure Monitor log alerts for application and Log Analytics conditions.

**Alternatives considered**

- Prometheus alerting for all conditions.
- Azure Monitor alerts for all conditions.
- Use each alerting mechanism for the data it handles best.

**Why this approach was selected**

Kubernetes metrics and application logs have different query requirements.

Prometheus rules are suitable for metrics-based conditions such as node readiness, pod restarts, and CPU throttling.

KQL-based Azure Monitor alerts are suitable for conditions based on application requests, latency, availability, and dependencies.

**Trade-offs**

Advantages:
- Appropriate query model for each telemetry type.
- Broader monitoring coverage.
- Integration with Azure Monitor Action Groups.

Disadvantages**
- Alert configuration is distributed across systems.
- Duplicate alerts must be avoided.
- Thresholds and evaluation windows require tuning.

**Outcome**

Prometheus and Azure Monitor provide complementary alerting capabilities, with an Azure Monitor Action Group configured for email notification.

---

## 9. Security and Operational Principles

The following principles guide the platform implementation.

| Principle | Implementation |
|---|---|
| Least privilege | Azure RBAC role assignments |
| Identity-based authentication | Managed identities and Workload Identity |
| Secret protection | Azure Key Vault |
| Private service communication | Private PostgreSQL connectivity |
| Workload isolation | Kubernetes namespaces and network policies |
| Workload hardening | Pod Security Admission |
| Application availability | Probes, HPA, and PDB |
| Secure external access | HTTPS and TLS certificates |
| Operational visibility | Logs, metrics, traces, dashboards, and alerts |

---

## 10. Future Considerations

These are potential future improvements, not claims about features already implemented.

| Area | Potential improvement | Reason |
|---|---|---|
| Network security | Additional network segmentation and controlled egress | Reduce unnecessary workload communication |
| Deployment automation | GitHub Actions or another CI/CD pipeline | Automate infrastructure and application delivery |
| Policy governance | Azure Policy for AKS and Azure resources | Enforce platform standards |
| Reliability | Multi-zone deployment where supported | Improve resilience to zonal failures |
| Observability | Service-level objectives and error budgets | Improve reliability measurement |
| Cost management | Resource tagging and workload cost analysis | Improve cost visibility |
| Security | Image scanning and admission controls | Improve container supply-chain security |
| Scaling | Workload and cluster capacity testing | Validate scaling behavior under load |

---

## 11. Conclusion

The decisions documented here establish the reasoning behind the Azure Kubernetes platform architecture.

The project demonstrates how infrastructure, networking, identity, Kubernetes, application workloads, ingress, database connectivity, and observability work together to form an operational cloud platform.

The emphasis is not simply on deploying Azure resources. It is on understanding the responsibilities, dependencies, alternatives, and trade-offs involved in designing and operating a Kubernetes platform.