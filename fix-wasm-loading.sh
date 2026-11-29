#!/bin/bash

# Script to resolve "Loading WASM module…" issue
# This fixes the missing WASI polyfill in the built app

set -e  # Exit on any error

echo "=== Resolving WASM Loading Issue ==="

# Step 1: Create assets directory if it doesn't exist
mkdir -p svelte-app/assets

# Step 2: Copy the WASI polyfill to assets (as required by app)
echo "Copying WASI polyfill..."
cp svelte-app/node_modules/@wasmer/wasi/dist/Library.esm.min.js svelte-app/assets/wasi-polyfill.min.js

# Step 3: Create a custom index.html with proper WASI injection
echo "Creating fixed index.html..."

cat > svelte-app/index.html.fixed << 'EOT'
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <title>Plant Care – Interactive WASM Demo</title>
  <style>
    body { font-family: -apple-system, Helvetica, Arial, sans-serif; margin: 2rem; }
    label, select, input { margin-right: 1rem; }
    #output { white-space: pre-wrap; background:#f0f0f0; padding:1rem; border-radius:4px; margin-top:1rem; }
    #history { margin-top:1rem; }
  </style>
</head>
<body>

<h1>Plant Care – Interactive WASM Demo</h1>

<label for="species">Species:</label>
<select id="species">
    <option value="snake-plant">Snake Plant</option>
    <option value="pothos">Pothos</option>
    <option value="ficus">Fiddle‑leaf Fig</option>
    <option value="fern">Boston Fern</option>
</select>

<label for="moisture">Current moisture (0‑6):</label>
<input type="range" id="moisture" min="0" max="6" value="3" step="1"
       oninput="document.getElementById('moistVal').textContent=this.value;">
<span id="moistVal">3</span>

<button id="runBtn" disabled>Get Recommendation</button>
<div id="status">Loading WASM module…</div>
<pre id="output"></pre>
<h2>History</h2>
<button id="clearHistoryBtn">Clear History</button>
<ul id="history"></ul>

<!-- Inject the WASI polyfill -->
<script src="./assets/wasi-polyfill.min.js"></script>

<!-- Import the built JS file -->
<script type="module" crossorigin src="./assets/index-DmUuxiWt.js"></script>

</body>
</html>
EOT

# Step 4: Move the fixed file into place (if needed)
echo "Applying fixes..."
cp svelte-app/index.html.fixed svelte-app/index.html

# Step 5: Show success message
echo "✅ Fix applied successfully!"
echo ""
echo "You can now run:"
echo "   cd /Users/ruben/Documents/plant-care-core/svelte-app"
echo "   npm run dev"
echo ""
echo "Or build with:"
echo "   npm run build"

