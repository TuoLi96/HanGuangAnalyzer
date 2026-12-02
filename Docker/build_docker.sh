#!/bin/bash
set -e

docker pull tuoli96/hanguang_base:latest
docker tag tuoli96/hanguang_base:latest hanguang_base:latest

mkdir -p img

docker build \
	--build-arg USER_NAME=hanguang \
	-f dockerfile \
	-t hanguang:latest \
	"$HG_ANALYZER_ROOT"

docker save -o img/hanguang_latest.tar hanguang:latest
