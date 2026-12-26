import { createHash, randomUUID } from 'node:crypto';
import { existsSync } from 'node:fs';
import { mkdir, mkdtemp, readFile, rename, rm, stat, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { dirname, resolve, join } from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { findMatlabSource } from './find-matlab-source.mjs';

const webRoot = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const validatorPath = resolve(webRoot, 'scripts/check-results.mjs');
const destinationPath = resolve(webRoot, 'public/data/results.json');
const previewPath = resolve(webRoot, 'dist/data/results.json');
// Served to the browser by Vite dev/preview so the UI can show real watcher state.
const statusPath = resolve(webRoot, 'public/data/sync-status.json');
const previewStatusPath = resolve(webRoot, 'dist/data/sync-status.json');
const sourceArgument = process.argv[2];
const watchMode = process.argv.slice(3).includes('--watch');
if (!sourceArgument) {
  console.error('Usage: npm run sync-matlab-results -- <MATLAB results.json path> [--watch]');
  process.exit(2);
}
let sourcePath = sourceArgument === '--auto' ? findMatlabSource() : resolve(sourceArgument);
let lastHash = '', generatedAt = null, lastSuccessAt = null, lastState = '';
const hashOf = (bytes) => createHash('sha256').update(bytes).digest('hex');

async function atomicWrite(path, contents) {
  await mkdir(dirname(path), { recursive: true });
  const temporaryPath = join(dirname(path), `.gharsafe-${randomUUID()}.tmp`);
  try {
    await writeFile(temporaryPath, contents, { flag: 'wx' });
    await rename(temporaryPath, path);
  } finally {
    await rm(temporaryPath, { force: true });
  }
}

async function syncOnce() {
  if (sourceArgument === '--auto') sourcePath = findMatlabSource();
  if (sourcePath.toLowerCase() === destinationPath.toLowerCase()) {
    throw new Error('MATLAB source must be separate from the web snapshot.');
  }
  const before = await stat(sourcePath);
  const contents = await readFile(sourcePath);
  const after = await stat(sourcePath);
  if (before.size !== after.size || before.mtimeMs !== after.mtimeMs) {
    throw new Error('Source changed during read; retrying.');
  }
  const hash = hashOf(contents);
  let destinationHash = '';
  try { destinationHash = hashOf(await readFile(destinationPath)); } catch {}
  if (hash === lastHash && hash === destinationHash) return;
  const dir = await mkdtemp(join(tmpdir(), 'gharsafe-results-'));
  try {
    const snapshot = join(dir, 'results.json');
    await writeFile(snapshot, contents);
    const validation = spawnSync(process.execPath, [validatorPath, snapshot], {
      cwd: webRoot, encoding: 'utf8', timeout: 15000,
    });
    if (validation.error) throw validation.error;
    if (validation.status !== 0) throw new Error((validation.stderr || validation.stdout || 'Validation failed').trim());
  } finally {
    await rm(dir, { recursive: true, force: true });
  }
  const data = JSON.parse(contents.toString('utf8'));
  await atomicWrite(destinationPath, contents);
  // Keep the production preview build in sync without a manual rebuild.
  if (existsSync(resolve(webRoot, 'dist'))) await atomicWrite(previewPath, contents);
  lastHash = hash;
  generatedAt = data.meta.generatedAt;
  lastSuccessAt = new Date().toISOString();
  console.log(`[SYNCED] MATLAB export generatedAt=${generatedAt}; ${contents.length} bytes.`);
}

async function check() {
  let state = 'synced', message = 'Watching MATLAB export file.';
  try {
    await syncOnce();
  } catch (error) {
    state = error?.code === 'ENOENT' ? 'waiting' : 'error';
    message = state === 'waiting' ? 'Waiting for MATLAB results.json.' : 'Export could not be validated or copied; previous display retained.';
    if (state !== lastState || !watchMode) console.error(`[SYNC ${state.toUpperCase()}] ${error.message}`);
    if (!watchMode) throw error;
  }
  if (watchMode) {
    const status = JSON.stringify({
      state, message, generatedAt, lastSuccessAt, checkedAt: new Date().toISOString(),
    });
    await atomicWrite(statusPath, status);
    if (existsSync(resolve(webRoot, 'dist'))) await atomicWrite(previewStatusPath, status);
  }
  lastState = state;
}

async function main() {
  console.log(`[${watchMode ? 'WATCHING' : 'IMPORTING'}] ${sourcePath}`);
  do {
    await check();
    if (watchMode) await new Promise((done) => setTimeout(done, 1000));
  } while (watchMode);
}
main().catch((error) => {
  console.error(`[SYNC FAILED] ${error.message}`);
  process.exitCode = 1;
});
