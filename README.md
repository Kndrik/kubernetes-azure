# T-CLO-902: Kubernetes Cluster on Azure with Laravel App Deployment and Monitoring

This project demonstrates the complete setup of a Kubernetes cluster on Azure, deploying a Laravel application with MySQL database, and implementing comprehensive monitoring with Prometheus and Grafana.

## 🎯 Project Overview

T-CLO-902 is a comprehensive infrastructure-as-code project that creates a production-ready Kubernetes cluster on Azure with the following components:

- **Infrastructure**: Azure VMs with Terraform
- **Kubernetes Cluster**: Multi-node cluster (1 control plane + 1 worker) with Ansible
- **Application**: Laravel PHP application with MySQL database
- **Ingress**: Nginx Ingress Controller for external access
- **Monitoring**: Prometheus, Grafana, and Alertmanager stack
- **CI/CD**: GitHub Actions for automated build and deployment

## 📁 Project Structure

```
T-CLO-902-PAR_3/
├── Ansible/                    # Ansible playbooks for cluster setup
├── Terraform/                  # Infrastructure as Code
├── myapp/                      # Custom Helm chart for Laravel app
├── monitoring/                 # Monitoring stack configuration
├── sample-app-master/          # Laravel application source code
├── .github/workflows/          # CI/CD pipelines
└── README.md                   # This file
```

## 🚀 Quick Start

### Prerequisites

- Azure CLI configured with appropriate permissions
- Terraform >= 1.1.0
- Ansible >= 2.9
- kubectl
- helm >= 3.0
- SSH key pair for Azure VMs

### 1. Infrastructure Setup with Terraform

Navigate to the Terraform directory and create the Azure infrastructure:

```bash
cd Terraform/infra_from_scratch
terraform init
terraform plan
terraform apply
```

This creates:

- 2 Ubuntu VMs (control plane + worker node)
- Virtual network with subnet
- Network Security Group with required ports (SSH, Kubernetes API, Nginx Ingress)
- Azure Container Registry
- Public IP addresses for external access

**Required ports:**

- 22: SSH access
- 6443: Kubernetes API
- 30182: Nginx Ingress HTTP
- 30821: Nginx Ingress HTTPS

### 2. Kubernetes Cluster Setup with Ansible

Configure your inventory file and run the Ansible playbooks:

```bash
cd Ansible
# Edit inventory.ini with your VM IPs
ansible-playbook -i inventory.ini site.yml
```

The main playbook (`site.yml`) performs:

- Common system preparation on all nodes
- Container runtime (containerd) installation
- Kubernetes components installation
- Control plane initialization with kubeadm
- Worker node joining
- Helm installation
- Nginx Ingress Controller deployment
- Monitoring stack deployment

### 3. Application Deployment

The application is automatically deployed via CI/CD pipeline, but you can also deploy manually:

```bash
# Deploy the Laravel application
helm install myapp ./myapp --namespace default --create-namespace
```

## 🔧 Ansible Playbooks

### Main Playbooks

- **`site.yml`**: Complete cluster setup (recommended)
- **`add_public_ssh_key.yml`**: Add SSH keys to VMs
- **`setup_control_plane.yml`**: Initialize control plane only
- **`join-worker-nodes.yml`**: Join worker nodes to cluster
- **`install-nginx-ingress.yml`**: Deploy Nginx Ingress Controller
- **`deploy-monitoring.yml`**: Deploy monitoring stack
- **`reset-cluster.yml`**: Reset/cleanup cluster
- **`cleanup-control-plane.yml`**: Clean up control plane

### Usage Examples

```bash
# Add SSH keys to all VMs
ansible-playbook -i inventory.ini add_public_ssh_key.yml -e "ssh_key='new public key'"

# Deploy only monitoring stack
ansible-playbook -i inventory.ini deploy-monitoring.yml

# Reset cluster for fresh start
ansible-playbook -i inventory.ini reset-cluster.yml
```

## 📦 Helm Charts

### Custom Laravel App Chart (`myapp/`)

The custom Helm chart deploys:

- Laravel PHP application
- MySQL database (Bitnami chart dependency)
- Database initialization job
- Service and Ingress configurations
- Horizontal Pod Autoscaler

**Key features:**

- MySQL dependency management
- Database initialization with migrations
- Configurable image tags and pull policies
- Service account and RBAC
- Health checks and readiness probes

### Monitoring Stack

Located in `monitoring/values.yaml`, configures:

- **Prometheus**: Metrics collection and storage
- **Grafana**: Visualization dashboard (admin/admin123)
- **Alertmanager**: Alert management
- **Node Exporter**: Node-level metrics
- **Kube State Metrics**: Kubernetes cluster metrics

**Access URLs:**

- Grafana: `http://<control-plane-ip>:30000` (admin/admin123)
- Prometheus: `http://<control-plane-ip>:30001`
- Alertmanager: `http://<control-plane-ip>:30002`

## 🔄 CI/CD Pipeline

### GitHub Actions Workflows

#### 1. Build and Push (`build_and_push_app_image.yml`)

**Trigger**: Push to main branch or manual dispatch

**Actions:**

- Builds Laravel Docker image
- Pushes to GitHub Container Registry
- Tags with branch name, SHA, and latest
- Enables caching for faster builds

#### 2. Deploy (`deploy.yml`)

**Trigger**: After successful build workflow

**Actions:**

- Connects to control plane VM via SSH
- Archives and transfers Helm chart
- Updates deployment with latest image
- Handles database initialization
- Sets deployment annotations for tracking

### Required Secrets

Configure these secrets in your GitHub repository:

- `VM_SSH_KEY`: Private SSH key for VM access
- `VM_USER`: VM username (adminuser)
- `VM_HOST`: Control plane VM public IP

## 🌐 Access Points

### Application Access

- **Laravel App**: `http://<control-plane-ip>:30182`
- **HTTPS**: `https://<control-plane-ip>:30821`

### Monitoring Access

- **Grafana**: `http://<control-plane-ip>:30000`
  - Username: `admin`
  - Password: `admin123`
- **Prometheus**: `http://<control-plane-ip>:30001`
- **Alertmanager**: `http://<control-plane-ip>:30002`

### Kubernetes API

- **API Server**: `https://<control-plane-ip>:6443`

## 📊 Monitoring Configuration

The monitoring stack is configured via `monitoring/values.yaml`:

### Key Configurations

- **Grafana**: Persistent storage (10Gi), NodePort service
- **Prometheus**: 7-day retention, 10Gi storage
- **Alertmanager**: 120h retention, 5Gi storage
- **Custom Scraping**: Laravel app metrics at `/metrics` endpoint

### Customization

Edit `monitoring/values.yaml` to:

- Change default passwords
- Adjust storage sizes
- Modify retention periods
- Add custom scrape configurations
- Configure additional ServiceMonitors

## 🗄️ Database Management

The Laravel application uses MySQL with:

- Automatic database initialization
- Migration support
- Seeding capabilities
- Persistent storage

### Database Operations

```bash
# Access MySQL pod
kubectl exec -it <mysql-pod-name> -- mysql -u root -p

# Run Laravel migrations
kubectl exec -it <laravel-pod-name> -- php artisan migrate

# Seed database
kubectl exec -it <laravel-pod-name> -- php artisan db:seed
```

## 🔒 Security Considerations

- SSH keys are managed via Azure console and Ansible
- Network Security Group restricts access to required ports
- Kubernetes RBAC is configured
- Service accounts with minimal permissions
- Secrets management for sensitive data

## 🛠️ Troubleshooting

### Common Issues

1. **SSH Connection Failed**

   - Verify SSH key is added to Azure VM
   - Check Network Security Group allows port 22

2. **Kubernetes API Unreachable**

   - Ensure port 6443 is open in NSG
   - Verify control plane is initialized

3. **Application Not Accessible**

   - Check Nginx Ingress is running
   - Verify NodePort services (30182, 30821)

4. **Monitoring Stack Issues**
   - Check persistent volume claims
   - Verify NodePort services (30000-30002)

### Useful Commands

```bash
# Check cluster status
kubectl get nodes
kubectl get pods --all-namespaces

# Check ingress status
kubectl get ingress --all-namespaces

# View logs
kubectl logs -f <pod-name> -n <namespace>

# Access shell
kubectl exec -it <pod-name> -n <namespace> -- /bin/bash
```

---

**Note**: This project is designed for educational purposes and demonstrates best practices for Kubernetes deployment on Azure with comprehensive monitoring and CI/CD automation.
