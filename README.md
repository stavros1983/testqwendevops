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

## Другие интересные варианты

| Приложение              | Почему интересно                                                          |
|-------------------------|---------------------------------------------------------------------------|
| **GitLab CE**           | Полный CI/CD прямо в кластере; тяжёлый, но очень поучительный             |
| **Grafana LGTM Stack**  | Логи+метрики+трейсинг одним стендом (Loki, Tempo, Mimir)                  |
| **Minecraft Server**    | StatefulSet, headless service, игровые порты — весёлая практика           |
| **Linkding / Wallabag** | Простой self-hosted bookmark/read-it-later сервис для первого опыта       |
| **Argo CD**             | GitOps: деплой всего остального через себя                                |
