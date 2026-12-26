import { defineConfig, type Plugin } from 'vite';
import react from '@vitejs/plugin-react';
import { readFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';

const files = {
  '/data/results.json': new URL('./public/data/results.json', import.meta.url),
  '/data/sync-status.json': new URL('./public/data/sync-status.json', import.meta.url),
};

function liveResults(): Plugin {
  return {
    name: 'gharsafe-live-results',
    configureServer(server) {
      server.middlewares.use(async (req, res, next) => {
        const path = req.url?.split('?')[0] as keyof typeof files;
        if (!Object.hasOwn(files, path)) return next();
        res.setHeader('Cache-Control', 'no-store');
        res.setHeader('Content-Type', 'application/json');
        try {
          res.end(await readFile(fileURLToPath(files[path])));
        } catch {
          res.statusCode = 404;
          res.end('{}');
        }
      });
    },
  };
}
export default defineConfig({
  plugins: [react(), liveResults()],
  server: {
    port: 5173,
    watch: { ignored: ['**/public/data/**', '**/.gharsafe-sync-status.json', '**/.gharsafe-*.tmp'] },
  },
});
