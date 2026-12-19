#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
BUILD="$ROOT/build"
APP="$BUILD/oblique-shell"
POLL=${OBLIQUE_POLL_SECONDS:-1}

snapshot() {
    find "$ROOT/shell" "$ROOT/packaging" -type f \( -name '*.cpp' -o -name '*.h' -o -name '*.qml' -o -name '*.txt' -o -name '*.ini' \) -print0 2>/dev/null |
        xargs -0 stat -f '%m %N' 2>/dev/null | sort
}

build_shell() {
    if [ "${1:-incremental}" = full ] || [ ! -f "$BUILD/CMakeCache.txt" ]; then
        cmake -S "$ROOT/shell" -B "$BUILD" -DCMAKE_BUILD_TYPE=Debug
    fi
    cmake --build "$BUILD" -j"${OBLIQUE_JOBS:-2}"
}

stop_shell() {
    if [ -n "${SHELL_PID:-}" ] && kill -0 "$SHELL_PID" 2>/dev/null; then
        kill "$SHELL_PID" 2>/dev/null || true
        wait "$SHELL_PID" 2>/dev/null || true
    fi
}

trap 'stop_shell; exit 0' INT TERM EXIT
build_shell full
LAST=$(snapshot)
"$APP" & SHELL_PID=$!
echo "Oblique dev shell running. Watching shell/ and packaging/"

while :; do
    sleep "$POLL"
    NOW=$(snapshot)
    if [ "$NOW" != "$LAST" ]; then
        if ! kill -0 "$SHELL_PID" 2>/dev/null; then
            echo "shell exited, restarting"
        else
            stop_shell
        fi
        if printf '%s\n' "$NOW" | grep -Eq 'CMakeLists|\.ini'; then
            build_shell full
        else
            build_shell incremental
        fi
        LAST=$NOW
        "$APP" & SHELL_PID=$!
    fi
done
