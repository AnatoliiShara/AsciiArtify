# AsciiArtify — PoC GitOps з **Argo CD** на k3d/k3s

Цей PoC розгортає **Argo CD** у локальному кластері **k3d** (на базі k3s) і показує, як отримати доступ до веб-інтерфейсу та CLI.

---

## TL;DR

```bash
# 1) Встановити Argo CD
kubectl create namespace argocd
kubectl -n argocd apply -f https://raw.githubusercontent.com/argoproj/argo-cd/v3.0.6/manifests/install.yaml

# 2) Дочекатися подів
kubectl -n argocd get pods -w

# 3) HTTPS порт-форвардинг (без редіректів)
kubectl -n argocd port-forward svc/argocd-server 8443:443
# Відкрити у браузері: https://localhost:8443  (self-signed → підтвердити виняток)

# 4) Отримати пароль admin
kubectl -n argocd get secret argocd-initial-admin-secret \
  -o jsonpath='{.data.password}' | base64 -d; echo
