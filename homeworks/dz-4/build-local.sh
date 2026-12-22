#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
[[ $(docker context show) == desktop-linux ]] || { echo 'Expected Docker Desktop desktop-linux'; exit 1; }
arch=$(docker info --format '{{.Architecture}}')
case "$arch" in aarch64|arm64) arch=arm64;; x86_64|amd64) arch=amd64;; *) echo "Unsupported architecture: $arch"; exit 1;; esac
build_dir=$(mktemp -d)
trap 'rm -rf "$build_dir"' EXIT
CGO_ENABLED=0 GOOS=linux GOARCH="$arch" go build -trimpath -o "$build_dir/users" .
cat > "$build_dir/Dockerfile" <<'DOCKERFILE'
FROM scratch
COPY users /users
USER 65532:65532
EXPOSE 8080
ENTRYPOINT ["/users"]
DOCKERFILE
docker build -t homework04-users:local "$build_dir"
