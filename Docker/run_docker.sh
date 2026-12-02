#!/bin/bash
set -e

BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
WORK_DIR="$BASE_DIR/workdir"

mkdir -p "$WORK_DIR"

docker pull tuoli96/hanguang:latest
docker tag tuoli96/hanguang:latest hanguang:latest

docker run -it \
    -e HOST_UID="$(id -u)" \
    -e HOST_GID="$(id -g)" \
	-e DS_API_KEY \
    -v "$WORK_DIR:/workdir" \
	--network host \
    --name hanguang \
    hanguang:latest
