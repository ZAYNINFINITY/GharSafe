import { spawn } from 'node:child_process';
import { existsSync } from 'node:fs';
import { homedir } from 'node:os';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { createInterface } from 'node:readline/promises';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const relative = 'GharSafe-Organized/matlab/output/results.json';
const candidates = [
  resolve(homedir(), 'MATLAB Drive', relative),
  resolve(homedir(), 'Documents', 'MATLAB Drive', relative),
  resolve(root, '../matlab/output/results.json'),
];
let source = process.argv[2] || process.env.GHARSAFE_RESULTS_PATH;
if (!source) {
  const suggested = candidates.find(existsSync) || candidates[0];
  const prompt = createInterface({ input: process.stdin, output: process.stdout });
  console.log('Use the local MATLAB Drive Connector copy for automatic MATLAB Online updates.');
  source = (await prompt.question(`Path to MATLAB output/results.json [${suggested}]: `)).trim() || suggested;
  prompt.close();
}
source = resolve(source.replace(/^"|"$/g, ''));
if (source.toLowerCase() === resolve(root, 'public/data/results.json').toLowerCase()) {
  throw new Error('Choose the MATLAB source file, not the web snapshot.');
}
console.log('MATLAB export source:', source);
console.log('This watches a file; it does not start or authenticate MATLAB Online.');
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
start('MATLAB file watcher', ['scripts/sync-matlab-results.mjs', source, '--watch']);
start('Web server', ['node_modules/vite/bin/vite.js', '--host', '127.0.0.1', '--strictPort',
  ...(process.env.GHARSAFE_NO_OPEN === '1' ? [] : ['--open'])]);
