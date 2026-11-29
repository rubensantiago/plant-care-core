#!/usr/bin/env bash
# ------------------------------------------------------------
# run‑wasm‑demo.command – builds and runs the PlantCareCore WASM demo
# ------------------------------------------------------------

# 1️⃣ Change to the folder that contains this script
cd "$(dirname "$0")"

set -e

bash ./build-wasm.sh
npm --prefix svelte-app run build

PORT="${PLANT_CARE_PORT:-8001}"
echo "🚀 Starting local web server on http://localhost:$PORT ..."
python3 -m http.server "$PORT" --bind 127.0.0.1 --directory svelte-app/dist &
SERVER_PID=$!
trap 'kill "$SERVER_PID" 2>/dev/null || true' EXIT

sleep 1
if ! kill -0 "$SERVER_PID" 2>/dev/null; then
    wait "$SERVER_PID"
    exit 1
fi

open "http://localhost:$PORT/"
wait "$SERVER_PID"
