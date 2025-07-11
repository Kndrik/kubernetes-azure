# Monitoring Stack

This directory contains the Prometheus monitoring stack configuration for the cluster.

## Components

- **Prometheus**: Metrics collection and storage
- **Grafana**: Metrics visualization and dashboards
- **Alertmanager**: Alert management
- **Node Exporter**: Node-level metrics
- **Kube State Metrics**: Kubernetes cluster metrics

## Installation

1. Add the Prometheus Community Helm repository:
```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
```

2. Install the monitoring stack:
```bash
helm install prometheus prometheus-community/kube-prometheus-stack -f values.yaml --namespace monitoring --create-namespace
```

## Access

### Grafana
- **URL**: http://grafana.local (via ingress)
- **Username**: admin
- **Password**: admin123 (change this in production)

### Prometheus
- **URL**: http://prometheus-kube-prometheus-prometheus.monitoring.svc.cluster.local:9090 (cluster internal)
- **External Access**: Use port-forward or create an ingress

## Configuration

The `values.yaml` file contains:
- Grafana configuration with ingress
- Prometheus storage and retention settings
- Alertmanager configuration
- Custom scrape configs for the Laravel app
- Resource limits and requests

## Monitoring Your Laravel App

The configuration includes a custom scrape job for your Laravel application. Make sure your Laravel app exposes metrics at `/metrics` endpoint.

## Useful Commands

```bash
# Check installation status
helm list -n monitoring

# Upgrade the installation
helm upgrade prometheus prometheus-community/kube-prometheus-stack -f values.yaml -n monitoring

# Uninstall
helm uninstall prometheus -n monitoring

# Port forward to access Prometheus UI
kubectl port-forward -n monitoring svc/prometheus-kube-prometheus-prometheus 9090:9090

# Port forward to access Grafana UI
kubectl port-forward -n monitoring svc/prometheus-grafana 3000:80
``` 