# Helm-чарт NGINX

Полноценный production-ready Helm-чарт для деплоя NGINX в Kubernetes.
Весь проект — это каталог [`helm-nginx/`](helm-nginx/) с подробными комментариями в каждом манифесте.

## Структура

```
helm-nginx/
├── Chart.yaml            # метаданные чарта (имя, версия, appVersion)
├── values.yaml           # все настройки установки (комментированы построчно)
└── templates/
    ├── _helpers.tpl      # вспомогательные шаблонные функции (имена, лейблы)
    ├── configmap.yaml    # nginx.conf + конфиг server-блока
    ├── deployment.yaml   # Deployment (поды, probes, securityContext)
    ├── service.yaml      # ClusterIP Service
    ├── ingress.yaml      # Ingress с TLS (опционально)
    ├── hpa.yaml          # HorizontalPodAutoscaler (опционально)
    ├── pdb.yaml          # PodDisruptionBudget (опционально)
    ├── serviceaccount.yaml
    ├── networkpolicy.yaml
    ├── servicemonitor.yaml  # для Prometheus Operator
    ├── NOTES.txt         # подсказка после helm install
    └── tests/test-connection.yaml  # helm test
```

## Быстрый старт

```bash
# 1. Установка
helm install nginx ./helm-nginx -n web --create-namespace

# 2. Проверка
kubectl get pods,svc,cm -n web
helm test nginx -n web

# 3. Локальный доступ без Ingress
kubectl port-forward -n web svc/nginx 8080:80
curl -s localhost:8080

# 4. Обновление (больше реплик / свой конфиг)
helm upgrade nginx ./helm-nginx --set replicaCount=5
helm upgrade nginx ./helm-nginx --set-file serverBlock=./my-site.conf

# 5. Откат / удаление
helm rollback nginx 1
helm uninstall nginx -n web
```

Подробная пошаговая инструкция — в [helm-nginx/README.md](helm-nginx/README.md).

## Валидация

```bash
helm lint --strict ./helm-nginx        # проверка чарта
helm template nginx ./helm-nginx       # рендер манифестов без кластера
helm package ./helm-nginx              # сборка .tgz
```
