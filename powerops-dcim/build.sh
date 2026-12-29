#!/usr/bin/env bash
# Builds the three images from a powerops-dcim clone next to this repository. Tags each with "local" and the code commit.
set -euo pipefail
cd "$(dirname "$0")"
code="${POWEROPS_CODE:-../../powerops-dcim}"
version="$(git -C "$code" rev-parse --short HEAD)$([ -z "$(git -C "$code" status --porcelain)" ] || echo -dirty)"
image() { # name, dockerfile, extra arguments
  docker build -q -f "$2" -t "powerops-$1:local" -t "powerops-$1:$version" --label "org.opencontainers.image.revision=$version" "${@:3}" "$code"
}
image api dotnet.Dockerfile --target api
image worker dotnet.Dockerfile --target worker
image web web.Dockerfile --build-context images=.
docker images --format '{{.Repository}}:{{.Tag}}  {{.Size}}' | grep '^powerops-.*:local'
