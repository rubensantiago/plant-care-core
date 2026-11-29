#!/usr/bin/env bash
# Build the WebAssembly module used by Root Ritual.
set -e

cd "$(dirname "$0")"

SDK=swift-6.4.3-RELEASE_wasm
BUILD_ARGS=(-c release --swift-sdk "$SDK")

echo "🔨 Building PlantCareCoreWasm.wasm ..."
swift build "${BUILD_ARGS[@]}" --product PlantCareCoreWasm \
    -Xlinker --export=recommendationJSON -Xlinker --export=malloc -Xlinker --export=free
BIN_DIR="$(swift build "${BUILD_ARGS[@]}" --show-bin-path)"
cp "$BIN_DIR/PlantCareCoreWasm.wasm" ./svelte-app/public/

echo "✅ Built and copied PlantCareCoreWasm.wasm for Root Ritual"

# Make sure the WASM file has proper permissions
chmod 644 ./svelte-app/public/PlantCareCoreWasm.wasm
