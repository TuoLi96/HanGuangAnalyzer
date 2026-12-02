#!/bin/bash
set -e

BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
WORK_DIR="$BASE_DIR/workdir"

mkdir -p "$WORK_DIR"

docker load -i "$BASE_DIR/Docker/img/hanguang_latest.tar"

docker run -it \
    -e HOST_UID="$(id -u)" \
    -e HOST_GID="$(id -g)" \
	-e DS_API_KEY \
    -v "$WORK_DIR:/workdir" \
	-v "$BASE_DIR/Config:/HanGuang/Config" \
	-v "$BASE_DIR/Document:/HanGuang/Document" \
	-v "$BASE_DIR/HTML:/HanGuang/HTML" \
	-v "$BASE_DIR/Metadata:/HanGuang/Metadata" \
	-v "$BASE_DIR/Scripts:/HanGuang/Scripts" \
	-v "$BASE_DIR/Source:/HanGuang/Source" \
	-v "$BASE_DIR/README.md:/HanGuang/README.md" \
	--network host \
    --name hanguang \
    hanguang:latest
