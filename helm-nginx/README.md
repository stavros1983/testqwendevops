# NGINX Helm Chart

Production-ready, stateless NGINX chart.

## Install
```bash
helm install nginx ./helm-nginx -n web --create-namespace
helm test nginx -n web
```

## Features
- Deployment with RollingUpdate (maxUnavailable: 0), checksum/config auto-restart on config change
- ConfigMap with full nginx.conf + templated server block (`serverBlock`, rendered via `tpl`)
- non-root (uid 101), drop ALL capabilities, seccomp RuntimeDefault
- Service / Ingress (TLS) / HPA / PDB / ServiceAccount / NetworkPolicy / ServiceMonitor
- `helm test` connection hook

## Key values
| value | default | description |
|---|---|---|
| replicaCount | 2 | pods (ignored when autoscaling.enabled) |
| serverBlock | healthz+static | nginx server{} block, Go-template enabled |
| image.tag | AppVersion | container tag |
| global.imageRegistry | "" | prefix for all images |
| ingress.enabled | false | create Ingress |
| autoscaling.enabled | false | HPA v2 |
| podDisruptionBudget.enabled | true | PDB minAvailable: 1 |

Full list in `values.yaml`. Validate: `helm lint . && helm template test .`
