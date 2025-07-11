# Monitoring Role

This Ansible role deploys a complete Prometheus monitoring stack to your Kubernetes cluster.

## Components Deployed

- **Prometheus**: Metrics collection and storage
- **Grafana**: Metrics visualization and dashboards  
- **Alertmanager**: Alert management
- **Node Exporter**: Node-level metrics
- **Kube State Metrics**: Kubernetes cluster metrics

## Dependencies

- `helm` role (installs Helm)
- Kubernetes cluster must be running
- `kubernetes.core` Ansible collection

## Usage

### In a Playbook

```yaml
- name: Deploy monitoring stack
  hosts: master
  become: yes
  roles:
    - monitoring
```

### Standalone

```bash
ansible-playbook -i inventory.ini deploy-monitoring.yml
```

## Variables

### Default Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `monitoring_values_file` | `../monitoring/values.yaml` | Path to Helm values file |
| `monitoring_namespace` | `monitoring` | Kubernetes namespace |
| `monitoring_release_name` | `prometheus` | Helm release name |
| `monitoring_timeout` | `300` | Helm operation timeout (seconds) |
| `grafana_admin_password` | `admin123` | Grafana admin password |
| `grafana_host` | `grafana.local` | Grafana ingress hostname |

### Override Variables

You can override these variables in your playbook:

```yaml
- name: Deploy monitoring stack
  hosts: master
  become: yes
  vars:
    grafana_admin_password: "my-secure-password"
    monitoring_timeout: 600
  roles:
    - monitoring
```

## Access

After deployment:

- **Grafana**: http://grafana.local (via ingress)
- **Prometheus**: Internal cluster access only
- **Port Forward**: `kubectl port-forward -n monitoring svc/prometheus-grafana 3000:80`

## Files

- `tasks/main.yml`: Main role tasks
- `defaults/main.yml`: Default variables
- `meta/main.yml`: Role metadata and dependencies 