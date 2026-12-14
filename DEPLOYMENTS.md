# Deployment Guide

## 1. Overview

This document describes the deployment procedure for the Azure Kubernetes platform and its ecommerce microservices application.

The deployment process is divided into the following stages:

1. Provision Azure infrastructure using Terraform.
2. Deploy Azure Managed Grafana configuration.
3. Connect to the Azure Kubernetes Service (AKS) cluster.
4. Configure environment-specific Helm values.
5. Initialize the PostgreSQL databases.
6. Deploy the ecommerce microservices application using Helm.
7. Install the F5 NGINX Ingress Controller.
8. Validate the deployed platform and application.

The procedure assumes that the required Azure resources, Terraform modules, container images, Helm charts and application configurations are available in the repository.

---

## 2. Prerequisites

Ensure the following tools are installed and configured on the deployment workstation:

| Tool | Purpose |
|---|---|
| Azure CLI | Authenticate and interact with Azure resources |
| Terraform | Provision and manage Azure infrastructure |
| kubectl | Manage Kubernetes resources |
| Helm | Deploy Kubernetes applications and platform components |
| Git | Retrieve and manage the project repository |

Before deployment, authenticate to Azure:

```bash
az login
```

Confirm the active Azure subscription:

```bash
az account show
```

If necessary, select the appropriate subscription:

```bash
az account set --subscription "<SUBSCRIPTION_ID>"
```

Ensure that the account has sufficient permissions to provision the required Azure resources and configure the AKS cluster.

---

## 3. Provision Azure Infrastructure

The core Azure infrastructure is managed through Terraform.

Navigate to the development environment's main Terraform configuration:

```bash
cd aks-kubernetes-platform/environment/development/main
```

Initialize Terraform if this is the first deployment or the working directory has not been initialized:

```bash
terraform init
```

Format and validate the Terraform configuration:

```bash
terraform fmt -recursive
terraform validate
```

Review the proposed infrastructure changes:

```bash
terraform plan
```

After reviewing the execution plan, provision the infrastructure:

```bash
terraform apply
```

Review the proposed changes and approve the operation when prompted.

Terraform provisions the Azure resources defined by the development environment, including the networking, identity, AKS, container registry, monitoring and supporting platform resources.

**Deployment checkpoint:** Confirm that Terraform completes successfully before proceeding to the Grafana configuration.

---

## 4. Deploy Azure Managed Grafana Configuration

Grafana configuration is maintained separately from the core Azure infrastructure.

This separation allows the Grafana resources, folders and dashboards to be managed independently.

Navigate to the Grafana Terraform configuration:

```bash
cd ../grafana
```

Initialize the Terraform working directory:

```bash
terraform init
```

### 4.1 Configure Grafana Authentication

Before running Terraform, generate an Azure Managed Grafana access token using the Azure CLI:

```bash
export GRAFANA_AUTH=$(az account get-access-token \
  --resource https://dashboard.azure.com \
  --query accessToken \
  --output tsv)
```

Configure the `grafana_auth_token` variable in the Grafana `terraform.tfvars` file using the generated token:

```hcl
grafana_auth_token = "<GRAFANA_AUTH_TOKEN>"
```

Use the value stored in the `GRAFANA_AUTH` environment variable.

Ensure that `terraform.tfvars` containing the authentication token is not committed to the Git repository.

### 4.2 Deploy Grafana Configuration

Review the proposed Grafana configuration changes:

```bash
terraform plan
```

Apply the configuration:

```bash
terraform apply
```

The Grafana Terraform configuration deploys the defined monitoring folders, dashboards and associated configuration.

The Grafana deployment depends on the core infrastructure being available because it uses outputs from the infrastructure Terraform state.

**Deployment checkpoint:** Confirm that the Grafana Terraform deployment completes successfully.

---

## 5. Connect to the AKS Cluster

After the infrastructure deployment has completed, retrieve the AKS cluster credentials.

Run:

```bash
az aks get-credentials \
  --resource-group rg-aks-kubernetes-development \
  --name aks-kubernetes-development
```

This command merges the AKS cluster credentials into the local Kubernetes configuration.

Verify the active Kubernetes context:

```bash
kubectl config current-context
```

Check the cluster nodes:

```bash
kubectl get nodes -o wide
```

Confirm that the expected nodes are available and in the `Ready` state.

Check the cluster namespaces:

```bash
kubectl get namespaces
```

The Kubernetes cluster should be accessible before proceeding with application deployment.

---

## 6. Configure Environment-Specific Helm Values

The ecommerce application is deployed using a Helm chart.

Before installing the application, update the environment-specific values file:

```text
helm/ecommerce-platform/values-<environment>.yaml
```

For the development environment, use:

```text
helm/ecommerce-platform/values-development.yaml
```

The values file contains environment-specific configuration used by the Helm chart.

### 6.1 Global configuration

Configure the shared deployment settings:

| Configuration | Description |
|---|---|
| `global.imageRegistry` | Container registry hosting the application images |
| `global.imageTag` | Default application image tag, where applicable |
| `global.imagePullPolicy` | Kubernetes container image pull policy |
| `global.tenantID` | Microsoft Entra tenant ID |

Ensure that the image registry and image references correspond to the images published for the target environment.

### 6.2 Identity configuration

Configure the Azure identity information required by the application and Kubernetes resources.

| Configuration | Description |
|---|---|
| `cluster_group.objectID` | Object ID of the relevant Microsoft Entra group |
| `managed_identity.clientID` | Client ID of the user-assigned managed identity used by the workload |

Use the correct identifiers from the target Azure environment.

### 6.3 Workload configuration

Configure the application platform features:

| Configuration | Description |
|---|---|
| `autoscaling.enabled` | Enables or disables application autoscaling |
| `networkPolicies.enabled` | Enables or disables Kubernetes network policies |
| `ingress.enabled` | Controls application ingress resources |

These settings determine which Kubernetes resources and platform capabilities are included in the Helm deployment.

### 6.4 Ingress and certificate configuration

Configure the application hostname and certificate management settings.

| Configuration | Description |
|---|---|
| `ingress.host` | DNS hostname used to access the application |
| `cert_manager.enabled` | Enables or disables certificate-management resources |
| `cert_manager.email` | Email address used for the certificate authority account configuration |

Ensure that the application hostname resolves to the public ingress endpoint and that the required ingress and certificate-management components are available.

### 6.5 Microservices configuration

The Helm chart manages five ecommerce microservices:

| Service | Container image | Application port |
|---|---|---:|
| Products | `product-service` | 3000 |
| Cart | `cart-service` | 3001 |
| Orders | `order-service` | 3002 |
| Payment | `payment-service` | 3003 |
| Checkout | `checkout-service` | 3004 |

For each service, review and configure:

- Deployment enablement.
- Container image name.
- Image tag.
- Container port.
- Initial replica count.

The image tags must correspond to versions available in the configured container registry.

The initial replica count defines the starting number of application pods. Where autoscaling is enabled, the Horizontal Pod Autoscaler manages replica adjustments according to its configured scaling policy.

### 6.6 Configuration review

Before proceeding, verify that:

- The container registry is correct.
- All required image tags exist.
- The tenant ID and identity identifiers are correct.
- The ingress hostname is correct.
- Certificate-management settings are appropriate for the environment.
- Application service configuration is correct.
- No credentials or sensitive values are committed to the repository.

The values file should contain configuration references rather than hardcoded passwords, tokens or other sensitive credentials.

---

## 7. Initialize PostgreSQL Databases

The ecommerce application uses Azure Database for PostgreSQL Flexible Server for persistent data storage.

Database initialization is performed after the PostgreSQL infrastructure has been provisioned and private connectivity from the AKS environment is available.

### 7.1 Connect to PostgreSQL

A temporary PostgreSQL client pod can be used to connect to the database from within the Kubernetes cluster.

Start the client:

```bash
kubectl run pg-client \
  --rm -it \
  --restart=Never \
  --image=postgres:17-alpine \
  -- bash
```

From the client container, connect to the PostgreSQL server:

```bash
psql \
  -h <POSTGRESQL_SERVER_FQDN> \
  -U <ADMIN_USERNAME> \
  -d postgres
```

The PostgreSQL administrator username is defined in the Terraform provisioning configuration, while the administrator password is configured in the environment's terraform.tfvars file.

Use the configured credentials to authenticate to the PostgreSQL server through its private endpoint.

### 7.2 Create application databases

The application uses separate databases for its microservices.

Create the following databases:

| Database | Associated service |
|---|---|
| `product_db` | Products service |
| `cart_db` | Cart service |
| `order_db` | Orders service |
| `payment_db` | Payment service |

This separation provides logical isolation between the application services' data.

### 7.3 Configure application database access

Create or configure the application database user and assign the required database permissions.

The application user should have the permissions necessary to:

- Connect to its assigned database.
- Create and use the required application schema objects.
- Read and write application records.
- Use database sequences where required.
- Perform the schema operations required by the application's migration process.

Follow the principle of least privilege when assigning database permissions.

The PostgreSQL administrator account should be reserved for administrative operations rather than being used as the application's normal runtime account.

### 7.4 Initialize database schemas

After creating the databases and configuring permissions, initialize the application schemas.

Each microservice is responsible for its own database schema.

The initialization process establishes the tables, relationships, constraints, indexes and other database objects required by each service.

#### 7.4.1 Connect to PostgreSQL

From the PostgreSQL client container, connect to the PostgreSQL server using the administrator credentials:

```bash
psql \
  -h <POSTGRESQL_SERVER_FQDN> \
  -U <ADMIN_USERNAME> \
  -d postgres
```

#### 7.4.2 Configure database access

Grant the application user permission to connect to each database:

```sql
GRANT CONNECT ON DATABASE product_db TO ecommerceadmin;
GRANT CONNECT ON DATABASE cart_db TO ecommerceadmin;
GRANT CONNECT ON DATABASE order_db TO ecommerceadmin;
GRANT CONNECT ON DATABASE payment_db TO ecommerceadmin;
```

#### 7.4.3 Initialize the Product Database

Connect to the product database:

```sql
\c product_db
```

Configure schema permissions:

```sql
GRANT USAGE, CREATE ON SCHEMA public TO ecommerceadmin;
```

Create the products table:

```sql
CREATE TABLE products (
    id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    price NUMERIC(10, 2) NOT NULL,
    currency VARCHAR(3) NOT NULL DEFAULT 'CAD',
    in_stock BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT products_price_non_negative
        CHECK (price >= 0)
);
```

Grant table permissions:

```sql
GRANT SELECT, INSERT, UPDATE, DELETE
ON TABLE public.products TO ecommerceadmin;
```

#### 7.4.4 Initialize the Cart Database

Connect to the cart database:

```sql
\c cart_db
```

Configure schema permissions:

```sql
GRANT USAGE, CREATE ON SCHEMA public TO ecommerceadmin;
```

Create the carts table:

```sql
CREATE TABLE carts (
    id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
```

Create the cart items table:

```sql
CREATE TABLE cart_items (
    id SERIAL PRIMARY KEY,
    cart_id VARCHAR(50) NOT NULL REFERENCES carts(id) ON DELETE CASCADE,
    product_id VARCHAR(50) NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 1 CHECK (quantity > 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (cart_id, product_id)
);
```

Grant table and sequence permissions:

```sql
GRANT SELECT, INSERT, UPDATE, DELETE
ON TABLE public.carts, public.cart_items TO ecommerceadmin;

GRANT USAGE, SELECT
ON SEQUENCE public.cart_items_id_seq TO ecommerceadmin;
```

#### 7.4.5 Initialize the Order Database

Connect to the order database:

```sql
\c order_db
```

Configure schema permissions:

```sql
GRANT USAGE, CREATE ON SCHEMA public TO ecommerceadmin;
```

Create the orders table:

```sql
CREATE TABLE orders (
    id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50) NOT NULL,
    total_amount NUMERIC(10, 2) NOT NULL,
    currency VARCHAR(3) NOT NULL DEFAULT 'CAD',
    status VARCHAR(30) NOT NULL DEFAULT 'pending',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
```

Create the order items table:

```sql
CREATE TABLE order_items (
    id SERIAL PRIMARY KEY,
    order_id VARCHAR(50) NOT NULL
        REFERENCES orders(id) ON DELETE CASCADE,
    product_id VARCHAR(50) NOT NULL,
    quantity INTEGER NOT NULL,
    unit_price NUMERIC(10, 2) NOT NULL
);
```

Grant table and sequence permissions:

```sql
GRANT SELECT, INSERT, UPDATE, DELETE
ON TABLE public.orders, public.order_items TO ecommerceadmin;

GRANT USAGE, SELECT
ON SEQUENCE public.order_items_id_seq TO ecommerceadmin;
```

#### 7.4.6 Initialize the Payment Database

Connect to the payment database:

```sql
\c payment_db
```

Configure schema permissions:

```sql
GRANT USAGE, CREATE ON SCHEMA public TO ecommerceadmin;
```

Create the payments table:

```sql
CREATE TABLE payments (
    id VARCHAR(50) PRIMARY KEY,
    order_id VARCHAR(50) NOT NULL,
    customer_id VARCHAR(50) NOT NULL,
    amount NUMERIC(10, 2) NOT NULL,
    currency VARCHAR(3) NOT NULL DEFAULT 'CAD',
    payment_method VARCHAR(50) NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'pending',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
```

Grant table permissions:

```sql
GRANT SELECT, INSERT, UPDATE, DELETE
ON TABLE public.payments TO ecommerceadmin;
```

#### 7.4.7 Populate Initial Product Data

After creating the product schema, populate the `products` table with initial seed data.

The seed data provides sample products for testing the ecommerce application and validating communication between the microservices.

#### 7.4.8 Verify Database Initialization

Verify that the tables were created successfully.

For the product database:

```sql
\c product_db
\dt
```

For the cart database:

```sql
\c cart_db
\dt
```

For the order database:

```sql
\c order_db
\dt
```

For the payment database:

```sql
\c payment_db
\dt
```

Confirm that the expected tables are present in each database before proceeding.

**Deployment checkpoint:** All four application databases must have their required tables and permissions configured before deploying the ecommerce microservices.

### 7.5 Verify database initialization

Before deploying the application, verify that:

- All four application databases exist.
- The application database user can connect to the required databases.
- The expected schemas and tables have been created.
- Required permissions are available.
- Database connectivity works from the AKS network.

Exit the PostgreSQL client when initialization is complete:

```sql
\q
```

**Deployment checkpoint:** PostgreSQL must be reachable and the required application databases must be initialized before application workloads are deployed.

---

## 8. Deploy the Ecommerce Application

The ecommerce microservices application is deployed using the project's Helm chart.

The Helm chart manages the Kubernetes resources required by the application, including Deployments, Services, configuration and other enabled workload resources.

### 8.1 Install the Helm release

From the repository root, execute:

```bash
helm install ecommerce-dev \
  helm/ecommerce-platform \
  --namespace development \
  --create-namespace \
  -f helm/ecommerce-platform/values-development.yaml
```

This command:

- Installs the `ecommerce-platform` Helm chart.
- Creates the `development` namespace if it does not exist.
- Uses the development environment values file.
- Creates the Helm release named `ecommerce-dev`.

### 8.2 Verify the Helm release

Check the release status:

```bash
helm status ecommerce-dev -n development
```

List the deployed releases:

```bash
helm list -n development
```

### 8.3 Verify application workloads

Check the application pods:

```bash
kubectl get pods -n development
```

Check the deployments:

```bash
kubectl get deployments -n development
```

Check the Kubernetes services:

```bash
kubectl get services -n development
```

Confirm that the expected microservices are deployed and that their pods reach the `Running` state.

Review pod events and logs if any workload fails to become ready.

---

## 9. Install the F5 NGINX Ingress Controller

The platform uses the F5 NGINX Ingress Controller to manage external HTTP and HTTPS traffic to the ecommerce application.

Install the controller using its Helm chart.

```bash
helm install nginx-ingress \
  oci://ghcr.io/nginx/charts/nginx-ingress \
  --version 2.9.1 \
  --namespace nginx-ingress \
  --create-namespace
```

This installs the NGINX Ingress Controller into the dedicated `nginx-ingress` namespace.

### 9.1 Verify the ingress controller

Check the namespace:

```bash
kubectl get namespaces
```

Check the controller pods:

```bash
kubectl get pods -n nginx-ingress
```

After verifying the controller services:

```bash
kubectl get services -n nginx-ingress
```

Confirm that the controller pods are healthy and that the ingress service has the expected external endpoint.

### Update the Helm Ingress Host

Copy the external IP address assigned to the NGINX Ingress Controller service.

Update the `ingress.host` value in the environment-specific Helm values file:

```yaml
ingress:
  enabled: true
  host: "172.134.100.222.nip.io"
```

Replace the example hostname with the hostname corresponding to the actual external IP address assigned to the ingress controller.

The hostname uses `nip.io` to provide DNS resolution to the ingress controller's external IP address without requiring a separately managed DNS record.

Ensure that the updated hostname matches the ingress host configured for the application and the hostname used during TLS certificate provisioning.

After updating the Helm values, apply the changes to the existing application release:

```bash
helm upgrade ecommerce-dev \
  helm/ecommerce-platform \
  --namespace development \
  -f helm/ecommerce-platform/values-development.yaml
```

Verify the ingress configuration:

```bash
kubectl get ingress -n development
```

Confirm that the application ingress resources reference the updated hostname.

### 9.2 Configure DNS

Create or update the application's DNS record so that the configured application hostname resolves to the public endpoint of the ingress controller.

Verify DNS resolution before testing external application access.

### 9.3 Validate ingress resources

Check the application's ingress resources:

```bash
kubectl get ingress -n development
```

Inspect the ingress configuration:

```bash
kubectl describe ingress -n development
```

Confirm that the ingress rules route requests to the correct Kubernetes Services.

---

## 10. TLS Certificate Management

The application uses cert-manager and Let's Encrypt for TLS certificate management.

Ensure that the certificate-management components and the required ACME issuer are installed and configured before expecting certificates to be issued.

The certificate workflow involves:

1. Creating the required certificate issuer.
2. Configuring the application hostname in the Ingress resource.
3. Requesting a certificate through cert-manager.
4. Completing the ACME domain-validation process.
5. Storing the issued certificate in a Kubernetes TLS Secret.
6. Using the TLS Secret in the Ingress configuration.

Verify the certificate resources:

```bash
kubectl get certificates -n development
```

Check certificate requests:

```bash
kubectl get certificaterequests -n development
```

Check ACME challenges:

```bash
kubectl get challenges -n development
```

Inspect certificate details if issuance is unsuccessful:

```bash
kubectl describe certificates -n development
```

A certificate should reach the `Ready` state before considering HTTPS configuration complete.

---

## 11. Post-Deployment Validation

After completing the deployment, validate the infrastructure, Kubernetes workloads, database connectivity, ingress and monitoring configuration.

### 11.1 Azure infrastructure

Verify the resource group:

```bash
az group show \
  --name rg-aks-kubernetes-development
```

Verify the AKS cluster:

```bash
az aks show \
  --resource-group rg-aks-kubernetes-development \
  --name aks-kubernetes-development
```

### 11.2 Kubernetes cluster

Check node health:

```bash
kubectl get nodes -o wide
```

Check namespaces:

```bash
kubectl get namespaces
```

### 11.3 Application workloads

Check deployments and pods:

```bash
kubectl get deployments,pods -n development
```

Check application services:

```bash
kubectl get services -n development
```

Check autoscaling and disruption budgets:

```bash
kubectl get hpa,pdb -n development
```

### 11.4 Ingress and certificates

Check ingress resources:

```bash
kubectl get ingress -n development
```

Check certificates:

```bash
kubectl get certificates -n development
```

Check the ingress controller:

```bash
kubectl get pods,services -n nginx-ingress
```

### 11.5 Application connectivity

Test the application through its configured hostname.

Verify that:

- The application hostname resolves correctly.
- HTTPS access is available.
- The ingress controller routes requests to the correct services.
- The application returns the expected HTTP responses.
- The microservices can communicate with one another.
- The services can connect to their respective PostgreSQL databases.

### 11.6 Monitoring and observability

Verify that the monitoring components are receiving data.

Check the following:

| Component | Validation |
|---|---|
| Container Insights | Kubernetes logs, events and inventory are available |
| Log Analytics | Expected Kubernetes tables contain data |
| Managed Prometheus | Kubernetes metrics can be queried |
| Application Insights | Application requests and dependencies are recorded |
| Azure Managed Grafana | Both operational dashboards display data |
| Azure Monitor | Configured alert rules are enabled |
| Action Groups | Notification routing is configured |

---

## 12. Deployment Completion Criteria

The deployment is considered successful when the following conditions are satisfied:

- [ ] Core Azure infrastructure is successfully provisioned through Terraform.
- [ ] Grafana configuration is successfully applied through Terraform.
- [ ] AKS credentials are configured and cluster access is verified.
- [ ] Environment-specific Helm values are correctly configured.
- [ ] PostgreSQL databases and application schemas are initialized.
- [ ] The ecommerce Helm release is successfully installed.
- [ ] All expected microservices are deployed and healthy.
- [ ] The F5 NGINX Ingress Controller is operational.
- [ ] Application ingress routes traffic to the correct services.
- [ ] TLS certificates are successfully issued and ready.
- [ ] Application database connectivity is verified.
- [ ] Kubernetes logs and events are available in Log Analytics.
- [ ] Managed Prometheus metrics are available.
- [ ] Application Insights receives application telemetry.
- [ ] Grafana dashboards display the expected monitoring data.
- [ ] Alert rules and notification routing are configured.

---

## 13. Operational Notes

### Environment separation

Each deployment environment should use its corresponding Terraform configuration and Helm values file.

Avoid reusing environment-specific identifiers, hostnames, image references or configuration values across environments without reviewing them.

### Terraform state

Terraform state files must be stored securely and must not be committed to the Git repository.

The core infrastructure and Grafana configuration use separate Terraform state files.

### Application secrets

Passwords, database credentials, connection strings and other sensitive values must not be stored directly in source code or committed Helm values files.

Azure Key Vault is used as the central secret-management service for application secrets.

### Helm upgrades

For subsequent application releases, use Helm upgrade rather than installing the same release again:

```bash
helm upgrade ecommerce-dev \
  helm/ecommerce-platform \
  --namespace development \
  -f helm/ecommerce-platform/values-development.yaml
```

Review the values and chart changes before applying an upgrade.

### Infrastructure changes

For infrastructure updates, review the Terraform execution plan before applying changes.

Avoid making manual Azure resource changes that conflict with Terraform-managed configuration.

### Database operations

Database schema changes should be managed through the application's migration process.

Database initialization and seed-data operations should be performed deliberately, with particular care when working with an environment containing persistent application data.

---

## 14. Deployment Workflow Summary

The complete deployment sequence is:

```text
Developer Workstation
        |
        v
Azure Authentication
        |
        v
Terraform - Core Infrastructure
        |
        v
Terraform - Grafana Configuration
        |
        v
Connect to AKS
        |
        v
Configure Environment Helm Values
        |
        v
Initialize PostgreSQL Databases
        |
        v
Deploy Ecommerce Helm Release
        |
        v
Install F5 NGINX Ingress Controller
        |
        v
Configure and Validate DNS / TLS
        |
        v
Validate Application and Database Connectivity
        |
        v
Validate Logs, Metrics, Dashboards and Alerts
```

The deployment process establishes the Azure infrastructure, prepares the Kubernetes environment, initializes application dependencies and deploys the ecommerce microservices application.

The resulting platform provides the infrastructure, security, application hosting, database connectivity and observability capabilities required to operate the containerized ecommerce workload.