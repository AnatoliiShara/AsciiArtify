AsciiArtify — Local Kubernetes Options (minikube vs kind vs k3d)
## 1) Вступ

AsciiArtify планує локально розгортати Kubernetes-кластер для розробки і PoC. Розглянуто три інструменти:

    minikube — single-node/мультинодовий локальний кластер, працює поверх гіпервізора або контейнерного рушія.

    kind (Kubernetes IN Docker) — піднімає кластери в контейнерах (nodes as Docker/Podman containers).

    k3d — обгортка над k3s (легкий Kubernetes від Rancher), що запускає кластер k3s у Docker/Podman-контейнерах.

Мета: вибрати просте, швидке та стабільне рішення для PoC, з можливістю автоматизації та інтеграції в GitHub.

| Критерій                        | **minikube**                                                                | **kind**                                                 | **k3d**                                                             |
| ------------------------------- | --------------------------------------------------------------------------- | -------------------------------------------------------- | ------------------------------------------------------------------- |
| Підтримка ОС/арх                | macOS, Linux, Windows; amd64/arm64                                          | macOS, Linux, Windows; amd64/arm64                       | macOS, Linux, Windows; amd64/arm64                                  |
| Залежність від Docker           | Не обов’язково: робить через драйвери (Docker/Podman/HyperKit/VirtualBox/…) | Переважно Docker; з Podman можливий (деякі застереження) | Переважно Docker; з Podman через `podman-docker` шім (застереження) |
| Multi-node                      | Так                                                                         | Так                                                      | Так                                                                 |
| Ingress з коробки               | Аддон `ingress` (Nginx)                                                     | Зазвичай самостійна інсталяція                           | Вбудований **Traefik** у k3s                                        |
| Локальний registry              | `minikube addons enable registry`                                           | `kind` має приклади “local registry”                     | `k3d registry create/use` (дуже просто)                             |
| Автоматизація (CI)              | Добре (CLI, addons)                                                         | Добре (CLI, declarative cluster YAML)                    | Відмінно (дуже швидкий старт, declarative YAML)                     |
| Продуктивність/швидкість старту | Добра                                                                       | Добра                                                    | **Найшвидше** (k3s легший)                                          |
| Споживання ресурсів             | Середнє                                                                     | Середнє                                                  | **Низьке** (легкий control-plane)                                   |
| UX/простота                     | Зрозуміло, багато гайдлайнів                                                | Для DevOps з Docker досвідчено                           | **Дуже простий флоу**: `k3d cluster create`                         |


## 3) Переваги та недоліки
minikube

+ Гнучкі драйвери (Docker/Podman/VirtualBox/…); аддони (ingress, dashboard).
+ Підходить для навчання та демо.
– One-node за замовчуванням; multi-node є, але важче ніж kind/k3d.
– Повільніше за k3d на слабших машинах.
kind

+ Простий reproducible-кластер у контейнерах; добре для CI; офіційний проєкт Kubernetes SIGs.
+ Мульти-нод, швидкий і легкий.
– Потребує точного налаштування ingress/LoadBalancer.
– Підтримка Podman не всюди безшовна.
k3d

+ Базується на k3s: легкий control-plane, дуже швидкий старт, менше пам’яті.
+ Вбудований Traefik як Ingress; простий локальний registry (k3d registry).
+ Дуже зручний CLI та декларативні конфіги.
– Орієнтується на Docker; під Podman — через сумісний шім (podman-docker), можливі кути.
## 4) Ризики ліцензування Docker та альтернатива Podman

    Docker Desktop для деяких комерційних сценаріїв може вимагати комерційну ліцензію.

    Альтернатива: Podman (rootless), що сумісний із Docker-CLI (alias docker=podman або пакет podman-docker).

    minikube: працює з драйвером Podman офіційно.

    kind/k3d: можливий запуск з Podman, але інколи потрібні workaround’и (версії, CNI, rootless нюанси). Для PoC рекомендуємо Docker Engine або Podman з podman-docker і тестом сумісності.

## 5) Рекомендація для PoC

Для стартапу AsciiArtify на етапі PoC рекомендую k3d:

    найшвидший старт/зупинка;

    легкий по ресурсах (важливо для ноутбуків);

    вбудований Traefik — одразу зручний Ingress;

    простий локальний registry і декларативні кластери;

    чудово лягає на GitHub Actions/Makefile/скрипти.

Альтернатива, якщо потрібна офіційна “ваніль” Kubernetes-бази — kind.
minikube залишити як варіант для новачків/демо з аддонами (особливо якщо зручно через Podman-драйвер).
## 6) Demo (asciinema)

Розгортання k3d-кластера і сервісу “Hello World” (Ingress через Traefik) + валідація `curl`.

[![asciicast](https://asciinema.org/a/C92Dy8kM8PA3PoXwOcv8VSKmP.svg)](https://asciinema.org/a/C92Dy8kM8PA3PoXwOcv8VSKmP)

> Пряме посилання (якщо прев’ю не грузиться):
> https://asciinema.org/a/C92Dy8kM8PA3PoXwOcv8VSKmP


## 7) Швидкий старт з k3d (локально)

    Потребує встановлених: k3d, kubectl, Docker/Podman.

7.1 Створити кластер з ingress-клаcом Traefik і порт-форвардингом 8080→80

k3d cluster create asciifartify \
  --agents 1 \
  --port "8080:80@loadbalancer" \
  --wait

7.2 Додати запис у /etc/hosts

echo "127.0.0.1 hello.local" | sudo tee -a /etc/hosts

7.3 Застосувати маніфест демо

demo/hello/hello.yaml:

apiVersion: apps/v1
kind: Deployment
metadata:
  name: hello
spec:
  replicas: 1
  selector:
    matchLabels: { app: hello }
  template:
    metadata:
      labels: { app: hello }
    spec:
      containers:
        - name: web
          image: nginxdemos/hello
          ports:
            - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: hello-svc
spec:
  selector: { app: hello }
  ports:
    - port: 80
      targetPort: 80
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: hello-ing
spec:
  ingressClassName: traefik
  rules:
    - host: hello.local
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: hello-svc
                port:
                  number: 80

Застосування:

kubectl apply -f demo/hello/hello.yaml
kubectl rollout status deploy/hello
kubectl get deploy,svc,ing

7.4 Перевірка

curl -I http://hello.local:8080
curl -s http://hello.local:8080 | head

7.5 Прибирання

k3d cluster delete asciifartify

## 8) Автоматизація
8.1 Скрипт (приклад)

scripts/k3d-hello.sh

#!/usr/bin/env bash
set -euo pipefail

CLUSTER=asciifartify
k3d cluster create "$CLUSTER" --agents 1 --port "8080:80@loadbalancer" --wait

grep -q "hello.local" /etc/hosts || echo "127.0.0.1 hello.local" | sudo tee -a /etc/hosts

kubectl apply -f demo/hello/hello.yaml
kubectl rollout status deploy/hello
kubectl get deploy,svc,ing

echo "Open: http://hello.local:8080"

8.2 GitHub Actions (скелет)

.github/workflows/k3d-ci.yml

name: k3d PoC check
on: [push, pull_request]
jobs:
  k3d:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: curl -s https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash
      - run: sudo apt-get update && sudo apt-get install -y conntrack
      - run: k3d cluster create ci --wait
      - run: kubectl apply -f demo/hello/hello.yaml
      - run: kubectl rollout status deploy/hello
      - run: kubectl get all -A
      - run: k3d cluster delete ci

## 9) Висновки

    k3d — найкращий вибір для PoC AsciiArtify: швидкий старт, низькі ресурси, вбудований Traefik, легка автоматизація.

    kind — чудовий для “ванільного” Kubernetes у контейнерах і CI-перевірок; інгрес налаштовується окремо.

    minikube — зручний для навчання/локальних демо, багато аддонів, добрий варіант під Podman-драйвер.

Рекомендація: починати PoC з k3d, а далі, за потреби сумісності з vanilla-K8s — паралельно підтримувати профілі під kind. Для середовищ без Docker Desktop — перевірити Podman (з podman-docker) або minikube з драйвером Podman.
Посилання

    k3d: https://k3d.io

    k3s: https://k3s.io

    kind: https://kind.sigs.k8s.io

    minikube: https://minikube.sigs.k8s.io

    Traefik Ingress: https://doc.traefik.io

    Podman: https://podman.io

    Asciinema: https://asciinema.