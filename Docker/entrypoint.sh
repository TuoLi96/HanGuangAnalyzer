#!/bin/bash
set -e

USER_NAME=hanguang
HANGUANG_INSTALL=/HanGuang/install

HOST_UID="${HOST_UID:-1000}"
HOST_GID="${HOST_GID:-1000}"

CURRENT_GID="$(id -g "$USER_NAME")"
if [ "$CURRENT_GID" != "$HOST_GID" ]; then
    groupmod -o -g "$HOST_GID" "$USER_NAME"
fi

CURRENT_UID="$(id -u "$USER_NAME")"
if [ "$CURRENT_UID" != "$HOST_UID" ]; then
    usermod -o -u "$HOST_UID" "$USER_NAME"
fi

chown -R "$HOST_UID:$HOST_GID" "/home/$USER_NAME"
chown -R "$HOST_UID:$HOST_GID" /opt/HanGuang-env
chown -R "$HOST_UID:$HOST_GID" /HanGuang

while IFS= read -r -d '' dir; do
    [[ "$dir" == "$HANGUANG_INSTALL/bin/Frontend/Compile" || \
       "$dir" == "$HANGUANG_INSTALL/bin/Frontend/Compile/"* ]] && continue

    if find "$dir" -maxdepth 1 -type f -executable -print -quit | grep -q .; then
        PATH="$dir:$PATH"
    fi
done < <(find "$HANGUANG_INSTALL" -type d -print0)

export PATH

exec gosu "$USER_NAME" "$@"
