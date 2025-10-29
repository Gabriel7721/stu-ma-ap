import { defineConfig } from 'vite';
import laravel from 'laravel-vite-plugin';
import react from '@vitejs/plugin-react';
import tailwindcss from '@tailwindcss/vite';
import { wayfinder } from '@laravel/vite-plugin-wayfinder';

const WAYFINDER_DISABLED =
  process.env.WAYFINDER_DISABLE === '1' ||
  process.env.CI === 'true';

export default defineConfig({
  plugins: [
    laravel({
      input: ['resources/css/app.css', 'resources/js/app.tsx'],
      ssr: 'resources/js/ssr.tsx',
      refresh: true,
    }),
    react(),
    tailwindcss(),
    wayfinder({
      formVariants: true,
      command: WAYFINDER_DISABLED
        ? 'true' 
        : 'php artisan wayfinder:generate --with-form',
    }),
  ],
  esbuild: {
    jsx: 'automatic',
  },
});
