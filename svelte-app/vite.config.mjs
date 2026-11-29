import { defineConfig } from 'vite';
import { svelte } from '@sveltejs/vite-plugin-svelte';

// Custom build to ensure WASI polyfill is included
export default defineConfig({
  base: './',
  plugins: [svelte()],
  server: { port: 5176 },
  
  // Ensure that WASI polyfill file is copied to dist/assets during build
  build: {
    assetsDir: 'assets',
    rollupOptions: {
      // Adds the WASI polyfill file to the output
      output: {
        assetFileNames: (assetInfo) => {
          if (assetInfo.name && assetInfo.name.includes('wasi-polyfill')) {
            return 'assets/[name][extname]';
          }
          return 'assets/[name][extname]';
        },
      },
    },
  },

  // Handle static assets correctly
  publicDir: 'public',
});
