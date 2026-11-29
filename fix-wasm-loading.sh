#!/usr/bin/env bash
# Fix for WASM loading issues in the plant care app

echo "Fixing WASM loading configuration..."

# Check if build script exists and is executable
if [ -f "build-wasm.sh" ]; then
    chmod +x build-wasm.sh
    echo "Made build-wasm.sh executable"
fi

# If there are any problematic WASM files, clean them up
if [ -f "svelte-app/public/PlantCareCoreWasm.wasm" ]; then
    echo "Cleaning existing WASM file..."
    rm svelte-app/public/PlantCareCoreWasm.wasm
fi

echo "Fixed WASM loading configuration. Run 'build-wasm.sh' to rebuild the WASM module."