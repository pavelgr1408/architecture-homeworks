#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
[[ $(docker context show) == desktop-linux ]] || { echo 'Expected Docker Desktop desktop-linux'; exit 1; }
network="homework04-smoke-$$"
postgres="$network-db"
app="$network-users"
proxy="$network-ingress"
runner="$network-newman"
password=$(openssl rand -hex 24)
cleanup() {
  docker rm -f -v "$runner" "$proxy" "$app" "$postgres" >/dev/null 2>&1 || true
  docker network rm "$network" >/dev/null 2>&1 || true
}
docker network create --internal --subnet "${HOMEWORK04_SUBNET:-10.245.84.0/24}" "$network" >/dev/null
trap cleanup EXIT
docker run -d --name "$postgres" --network "$network" --network-alias homework04-db -e POSTGRES_DB=users -e POSTGRES_USER=users -e POSTGRES_PASSWORD="$password" postgres:17-alpine >/dev/null
for i in {1..60}; do
  if docker exec "$postgres" pg_isready -h 127.0.0.1 -U users -d users >/dev/null 2>&1; then break; fi
  sleep 1
done
docker exec "$postgres" pg_isready -h 127.0.0.1 -U users -d users
connection=(-e PGHOST=homework04-db -e PGPORT=5432 -e PGDATABASE=users -e PGUSER=users -e PGPASSWORD="$password" -e PGSSLMODE=disable)
docker run --rm --network "$network" "${connection[@]}" homework04-users:local --migrate-only
docker run --rm --network "$network" "${connection[@]}" homework04-users:local --migrate-only
docker run -d --name "$app" --network "$network" --network-alias users "${connection[@]}" -e HTTP_PORT=8080 homework04-users:local >/dev/null
docker create --name "$proxy" --network "$network" --network-alias arch.homework nginx:1.30-alpine >/dev/null
docker cp nginx-smoke.conf "$proxy:/etc/nginx/conf.d/default.conf"
docker start "$proxy" >/dev/null
# Use a locally installed Newman package, copied into a disposable container.
docker create --name "$runner" --network "$network" node:22-alpine node /node_modules/newman/bin/newman.js run /users.postman_collection.json --reporters cli >/dev/null
docker cp "$NEWMAN_DIR/node_modules" "$runner:/node_modules"
docker cp postman/users.postman_collection.json "$runner:/users.postman_collection.json"
docker start -a "$runner"
exit "$(docker inspect -f '{{.State.ExitCode}}' "$runner")"
