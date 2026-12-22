# ДЗ-4. Инфраструктурные паттерны

Учебный микросервис пользователей, построенный с использованием подходов Food Platform. Самостоятельный Go-модуль, отдельные БД, сеть и контейнеры. Для задания достаточно локального учебного окружения. API доступен только на учебном стенде и не предназначен для публичного размещения.

## 1. Соответствие исходной проектной работы

| Требование ДЗ | Фактура Food Platform | Вывод |
| --- | --- | --- |
| Создание пользователя | `services/auth/internal/httpapi/api.go` (`POST /auth/register`), `contracts/openapi/auth.yaml` | Есть регистрация |
| Получение пользователя | `GET /auth/me`, `services/auth/internal/store/postgres.go` (`UserByID`) | Есть чтение собственного профиля |
| Изменение и удаление | `UpdateLogin`, `DeleteUsers` в `services/auth/internal/store/postgres.go`; очистка legacy dev-пользователей в `services/auth/cmd/auth-service/main.go` | Внешнего REST CRUD для произвольных пользователей нет |
| PostgreSQL | `services/auth/migrations/001_create_auth_schema.sql` содержит `users`, `user_roles`, `refresh_tokens`, `user_devices`; `deploy/k8s-dev/postgres.yaml` | Реализовано; dev-манифест БД не является Helm-чартом отдельной БД |
| ConfigMap | `deploy/charts/service/templates/configmap.yaml`, `deploy/values/auth.yaml` | Конфигурация приложения вынесена в ConfigMap |
| Secret | `deploy/charts/service/templates/deployment.yaml`, `deploy/values/auth.yaml`, цель `k8s-dev-secrets` в `Makefile` | Deployment подхватывает существующий Secret с `DATABASE_URL` |
| Job | `deploy/charts/service/templates/migrate-job.yaml`, `services/auth/cmd/auth-service/main.go` | Helm hook вызывает `--migrate-only` |
| Ingress | `deploy/charts/service/templates/ingress.yaml`, `deploy/charts/service/values.yaml`, `deploy/values/gateway.yaml` | `arch.homework`, путь `/`, в исходном проекте через gateway |
| Postman | `postman/auth/auth.postman_collection.json`, `postman/auth/arch-homework.postman_environment.json` | Коллекция auth не закрывает полный CRUD пользователей |

## 2. Минимальная учебная реализация

Сохранены модель пользователя и идентификатор UUID, PostgreSQL через pgx, маршрутизатор Go `net/http`, отдельная миграция и разделение настроек и учетных данных. Учебная сущность содержит имя и email. JWT, пароли пользователей, роли и внешние интеграции для задания не нужны.

| Метод | Путь | Результат |
| --- | --- | --- |
| POST | `/users` | `201`, новый пользователь и заголовок `Location` |
| GET | `/users/{id}` | `200`, пользователь |
| PUT | `/users/{id}` | `200`, измененный пользователь |
| DELETE | `/users/{id}` | `204` |
| GET | `/users/{id}` после удаления | `404` |

Тело POST и PUT — `{"name":"Homework User","email":"user@example.test"}`. Email уникален, конфликт возвращает `409`, неверные входные данные — `400`. SQL параметризован. Job создаёт таблицу до старта Deployment, повторный запуск допустим.

```mermaid
flowchart LR
    C[Postman / Newman] -->|HTTP arch.homework| I[Ingress nginx]
    I --> S[Service users]
    S --> A[Deployment users]
    A --> DB[(PostgreSQL StatefulSet + PVC)]
    CM[ConfigMap users-config] --> A
    SEC[Secret users-db] --> A
    CM --> J[Job users-migrate]
    SEC --> J
    SEC --> DB
    J --> DB
```

## 3. Развёртывание в отдельном Kubernetes-кластере

[Исходный код и манифесты в GitHub](https://github.com/pavelgr1408/architecture-homeworks/tree/master/homeworks/dz-4).

Не используйте существующий кластер Food Platform. Команды рассчитаны на отдельный kind-кластер с Docker Desktop, Helm, kubectl и установленным kind. Порт 18084 выбран для исключения пересечения с основным проектом. Убедитесь, что имя кластера и порт свободны. Команды выполняются из корня этого учебного комплекта.

```bash
# Проверить Docker context и список учебных кластеров
docker context show
kind get clusters
# Если homework04 уже существует, выбрать новое имя и отдельную конфигурацию.
# Изолированный kubeconfig без записи в основной kubeconfig.
export KUBECONFIG="$PWD/homework04.kubeconfig"
# Выберите свободную подсеть; сеть используется только для этого ДЗ.
docker network create --subnet 10.245.85.0/24 homework04-kind
KIND_EXPERIMENTAL_DOCKER_NETWORK=homework04-kind \
  kind create cluster --name homework04 --config kind.yaml --kubeconfig "$KUBECONFIG"
kubectl --kubeconfig "$KUBECONFIG" config current-context
# Ожидается kind-homework04.
```

Установка ingress controller в созданный кластер. Здесь используется Helm-чарт ingress-nginx с фиксированной версией 4.15.1 для учебного воспроизведения.

```bash
helm upgrade --install homework04-ingress ingress-nginx \
  --repo https://kubernetes.github.io/ingress-nginx --version 4.15.1 \
  --kubeconfig "$KUBECONFIG" --namespace ingress-nginx --create-namespace \
  --set controller.service.type=NodePort \
  --set controller.service.nodePorts.http=30080 --wait --timeout 5m

docker build -t homework04-users:local .
kind load docker-image homework04-users:local --name homework04
```

Если локальный кэш содержит только ARM64-слои многоархитектурных образов, `kind load` может завершиться ошибкой отсутствующего digest. В проверенном учебном окружении использован импорт платформенного архива прямо в отдельную ноду. Для Linux/amd64 замените платформу на `linux/amd64`.

```bash
docker image save --platform linux/arm64 -o /tmp/homework04-app-images.tar \
  homework04-users:local postgres:17-alpine
docker exec -i homework04-control-plane ctr -n k8s.io images import \
  --platform linux/arm64 --digests - < /tmp/homework04-app-images.tar
```

### Namespace, ConfigMap и Secret

```bash
kubectl --kubeconfig "$KUBECONFIG" apply -f k8s/00-namespace.yaml
kubectl --kubeconfig "$KUBECONFIG" apply -f k8s/01-configmap.yaml
# Однократно создаётся случайный пароль для отдельной учебной БД.
kubectl --kubeconfig "$KUBECONFIG" -n homework04 create secret generic users-db \
  --from-literal=PGUSER=users --from-literal=PGDATABASE=users \
  --from-literal=PGPASSWORD="$(openssl rand -hex 24)"
```

Не пересоздавайте Secret при повторной установке с сохранённым PVC. Пароль не хранится в Git. ConfigMap содержит адрес БД, порт, HTTP-порт и локальный параметр SSL. PostgreSQL штатно получает пароль из того же Secret.

### Установка БД из Helm

Чарт `charts/postgresql` хранится в комплекте. Использует официальный контейнер PostgreSQL 17, один StatefulSet, Service и отдельный PVC. `charts/postgresql/values.yaml` задаёт образ, имя Secret и размер PVC. Для создания PVC нужен стандартный StorageClass kind.

```bash
helm upgrade --install homework04-db ./charts/postgresql \
  --kubeconfig "$KUBECONFIG" --namespace homework04 \
  -f charts/postgresql/values.yaml --wait --timeout 5m
```

### Первоначальные миграции и запуск приложения

```bash
kubectl --kubeconfig "$KUBECONFIG" apply -f k8s/02-migration.yaml
kubectl --kubeconfig "$KUBECONFIG" -n homework04 wait \
  --for=condition=complete job/users-migrate --timeout=180s
kubectl --kubeconfig "$KUBECONFIG" -n homework04 logs job/users-migrate
kubectl --kubeconfig "$KUBECONFIG" apply -f k8s/03-app.yaml
kubectl --kubeconfig "$KUBECONFIG" -n homework04 rollout status deployment/users --timeout=180s
kubectl --kubeconfig "$KUBECONFIG" -n homework04 get pods,svc,ingress,jobs,pvc
```

При повторном применении завершённая Job сохраняется. Чтобы повторно проверить миграцию в учебном кластере, удалите только `job/users-migrate`, затем снова примените `02-migration.yaml` и дождитесь `Complete`.

### Проверка Newman

Установите Newman `npm install -g newman@6.2.3`. Для проверки Kubernetes через локальный порт обеспечьте разрешение `arch.homework` в `127.0.0.1` на своей машине. Если у домена уже есть подходящая запись, менять её не требуется. Порт 18084 выделен для учебного кластера.

```bash
newman run postman/users.postman_collection.json \
  --env-var base_url=http://arch.homework:18084
```

В коллекции задан базовый URL `http://arch.homework`. В Docker smoke-проверке этот адрес работает без изменения hosts через DNS-алиас учебной сети. Для Kubernetes можно использовать Newman внутри выделенной Docker-сети kind, как при фактической проверке. В этом варианте домен разрешается в IP учебной ноды, а `30080` является NodePort Ingress-контроллера. Изменять системный `/etc/hosts` не требуется.

```bash
mkdir -p /tmp/homework04-newman
npm install --prefix /tmp/homework04-newman newman@6.2.3
node_ip=$(docker inspect -f '{{(index .NetworkSettings.Networks "homework04-kind").IPAddress}}' homework04-control-plane)
docker create --name homework04-k8s-newman --network homework04-kind \
  --add-host "arch.homework:$node_ip" node:22-alpine \
  node /node_modules/newman/bin/newman.js run /users.postman_collection.json \
  --env-var base_url=http://arch.homework:30080 --reporters cli
docker cp /tmp/homework04-newman/node_modules homework04-k8s-newman:/node_modules
docker cp postman/users.postman_collection.json homework04-k8s-newman:/users.postman_collection.json
docker start -a homework04-k8s-newman
docker inspect -f '{{.State.ExitCode}}' homework04-k8s-newman
docker rm homework04-k8s-newman
```

### Удаление учебного стенда

Команда ниже удаляет только изолированный кластер homework04 и его учебные данные. Убедитесь, что это именно созданный для ДЗ кластер.

```bash
kind delete cluster --name homework04 --kubeconfig "$KUBECONFIG"
docker network rm homework04-kind
```

## 4. Фактически выполненные проверки

- `go test ./...` и `go vet ./...` — успешная сборка и статический анализ; отдельных unit tests нет.
- `helm lint charts/postgresql -f charts/postgresql/values.yaml` — успешно (`assets/evidence/helm-lint.txt`). Готовый рендер в `assets/evidence/database-rendered.yaml`. YAML и основные ссылки между ресурсами проверены (`assets/evidence/manifest-check.txt`).
- В изолированной внутренней Docker-сети выполнены старт нового PostgreSQL, миграция, повторная миграция, запуск Go-сервиса и Nginx. Newman выполнен по точному адресу `http://arch.homework`, 7 запросов, 11 утверждений, 0 ошибок. [Фактический вывод Newman](assets/evidence/newman.txt). Все временные контейнеры, их временные данные и сеть удалены после прогона.
- Kubernetes-прогон выполнен 22.12.2026 в отдельном kind v0.33.0 / Kubernetes v1.37.0, namespace `homework04`. Контроллер ingress-nginx v1.15.1 установлен Helm-чартом 4.15.1. PostgreSQL установлен локальным Helm-чартом, StatefulSet `1/1 Ready`, PVC `Bound`, ConfigMap и Secret созданы. Job `users-migrate` завершилась `Complete`. Deployment `users` — `2/2 Ready`, 2 адреса в EndpointSlice, Ingress с host `arch.homework`. [Журнал развёртывания Kubernetes](assets/evidence/kubernetes.txt).
- Newman прошёл через реальный Kubernetes Ingress по `http://arch.homework:30080/users`: 7 запросов, 11 утверждений, 0 ошибок, код завершения 0. [Фактический вывод Newman в Kubernetes](assets/evidence/newman-kubernetes.txt). Создание, получение, изменение, повторное чтение, удаление, проверка 404 и отклонение неверного ввода подтверждены.
- В этом окружении использовались локальные ARM64-образы приложения, PostgreSQL и официальных контейнеров ingress-nginx. Из-за ограничения доступа к реестру образы контроллера и admission job импортированы из локального кэша с теми же версиями, в Helm-вызове использованы их локальные теги. Скачивание образов из удалённого реестра внутри Pod отдельно не проверялось.
- Исходный проект Food Platform повторно проверен после Kubernetes-прогона. Его состояние совпало с исходным снимком. Учебный кластер оставлен доступным для демонстрации.

Повторить Docker smoke можно без Kubernetes. Сначала соберите образ и установите Newman во временную директорию:

```bash
docker build -t homework04-users:local .
mkdir -p /tmp/homework04-newman
npm install --prefix /tmp/homework04-newman newman@6.2.3
NEWMAN_DIR=/tmp/homework04-newman ./docker-smoke.sh
```

При пересечении с существующей Docker-сетью задайте свободную подсеть через `HOMEWORK04_SUBNET` (скрипт по умолчанию использует `10.245.84.0/24`). В ходе проверки стандартная сборка потребовала доступ к реестру Docker, который был ограничен. Образ фактически собран из локально скомпилированного статического бинарного файла Linux/ARM64 на базе `scratch`; содержимое `Dockerfile` приведено к тому же итоговому базовому образу. Воспроизводимый локальный вариант — `./build-local.sh`.

## 5. Дополнительное задание

Универсальный Helm-чарт `deploy/charts/service` исходного проекта пригоден для упаковки приложения. Он уже содержит нужные шаблоны Deployment, Service, ConfigMap, Ingress и Job. Для переноса достаточно адаптировать values и имя Secret, в том числе передать параметры БД для hook Job до создания ConfigMap. Обязательная часть выполнена простыми манифестами. Дополнительный чарт приложения не включён.

## 6. Неприкосновенность проекта

Исходный репозиторий использован для чтения. Сравнение HEAD, Git status (включая имена неотслеживаемых файлов) и контрольных сумм отслеживаемых изменений до и после в [отчёте о целостности](assets/evidence/source-integrity.txt). Все созданные учебные файлы находятся вне корня Food Platform. Существующие контейнеры, базы, образы и Kubernetes-ресурсы Food Platform не менялись.
