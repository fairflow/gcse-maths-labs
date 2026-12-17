import { svelte } from '@sveltejs/vite-plugin-svelte'
import { defineConfig } from 'vite'

// base './' so the build works from GitHub Pages at /laor-labs/
export default defineConfig({
  base: './',
  plugins: [svelte()],
})
