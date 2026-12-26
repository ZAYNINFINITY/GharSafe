import { spawn } from 'node:child_process';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { findMatlabSource } from './find-matlab-source.mjs';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const source = process.argv[2] || '--auto';
console.log('MATLAB export source:', source === '--auto' ? findMatlabSource() : resolve(source));
console.log('Automatic sync requires MATLAB Drive Connector running on this computer.');
const workers = [];
let closing = false;
function stop(code = 0) {
  if (closing) return;
  closing = true;
  for (const child of workers) child.kill();
  process.exitCode = code;
}
function start(name, args) {
  const child = spawn(process.execPath, args, { cwd: root, stdio: 'inherit' });
  workers.push(child);
  child.on('error', (error) => { console.error(name, error.message); stop(1); });
  child.on('exit', (code) => {
    if (!closing) { console.error(`[${name}] stopped (${code})`); stop(1); }
  });
}
process.on('SIGINT', () => stop());
process.on('SIGTERM', () => stop());
const port = Number(process.env.GHARSAFE_PORT || 4173);
start('MATLAB file watcher', ['scripts/sync-matlab-results.mjs', source, '--watch']);
start('Web server', ['node_modules/vite/bin/vite.js', '--config', 'vite.config.ts', '--host', '127.0.0.1',
  '--port', String(port), '--strictPort', ...(process.env.GHARSAFE_NO_OPEN ? [] : ['--open'])]);
console.log(`GharSafe dashboard: http://127.0.0.1:${port}`);
