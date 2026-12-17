import { svelte } from '@sveltejs/vite-plugin-svelte'
import { defineConfig } from 'vite'

// base './' so the build works from a GitHub Pages project path
export default defineConfig({
  base: './',
  plugins: [svelte()],
})
