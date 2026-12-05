# 🚀 Vaultwarden — Self-hosted Password Manager в Kubernetes

**Рекомендуемое приложение: [Vaultwarden](https://github.com/dani-garcia/vaultwarden)** — лёгкая
Rust-реализация сервера Bitwarden. Это «интересный» выбор, потому что он даёт сразу несколько
задач уровня production:

- 🔐 End-to-end шифрование + работа с секретами (StatefulSet, PVC)
- 🗄️ Бэкенд на SQLite или PostgreSQL (StatefulSet для БД)
- 📧 SMTP-конфигурация для приглашений и 2FA
- 🌐 Ingress + cert-manager (Let's Encrypt TLS)
- 💾 Backup через VolumeSnapshot / cron-джобу
- 📈 Health probes, resource limits, PodDisruptionBudget — отличная тренировка SRE-практик

## Структура проекта

```
k8s/
├── namespace.yaml        # отдельный namespace vault
├── postgres.yaml         # PostgreSQL (StatefulSet + Secret + PVC)
├── vaultwarden.yaml      # Vaultwarden Deployment + Service + ConfigMap
├── ingress.yaml          # Ingress + annotations cert-manager
└── kustomization.yaml    # всё вместе
```

## Быстрый старт

```bash
# Нужен кластер (minikube / kind) + kubectl; cert-manager опционально для TLS
kubectl apply -k k8s/

# Домен для теста:
echo "127.0.0.1 vault.localtest.me" | sudo tee -a /etc/hosts
open http://vault.localtest.me
```

> ⚠️ После создания своего аккаунта установите `SIGNUPS_ALLOWED=false`,
> иначе любой сможет зарегистрироваться в вашем хранилище паролей.

## Stateless-вариант: `k8s-stateless/` (traefik/whoami)

Если хочется что-то совсем простое и **stateless** — в `k8s-stateless/` лежит
готовый деплой [traefik/whoami](https://github.com/traefik/whoami): крошечный Go-сервис,
который возвращает информацию о запросе (заголовки, метод, имя пода). Идеален для
экспериментов с балансировкой, HPA, rolling update и ingress-маршрутизацией.

```bash
kubectl apply -k k8s-stateless/
kubectl port-forward -n whoami svc/whoami 8080:80
curl -s localhost:8080 | jq .   # повторите несколько раз — будет меняться "hostname" пода
```

Что демонстрирует:
- Deployment + ClusterIP Service (без томов и БД вообще)
- HorizontalPodAutoscaler по CPU (проверить: `for i in $(seq 1 1000); do curl -s localhost:8080 >/dev/null & done`)
- PodDisruptionBudget, readiness/liveness probes
- Hardened securityContext: non-root, `readOnlyRootFilesystem`, dropped capabilities
- RollingUpdate без даунтайма (`maxUnavailable: 0`)

## Другие интересные варианты

| Приложение              | Почему интересно                                                          |
|-------------------------|---------------------------------------------------------------------------|
| **GitLab CE**           | Полный CI/CD прямо в кластере; тяжёлый, но очень поучительный             |
| **Grafana LGTM Stack**  | Логи+метрики+трейсинг одним стендом (Loki, Tempo, Mimir)                  |
| **Minecraft Server**    | StatefulSet, headless service, игровые порты — весёлая практика           |
| **Linkding / Wallabag** | Простой self-hosted bookmark/read-it-later сервис для первого опыта       |
| **Argo CD**             | GitOps: деплой всего остального через себя                                |

## helm-nginx/
Полноценный Helm-чарт для NGINX (stateless): Deployment+ConfigMap (nginx.conf и шаблонизированный serverBlock с /healthz), Service, Ingress, HPA, PDB, SA, NetworkPolicy, ServiceMonitor, helm tests. `helm install nginx ./helm-nginx`
