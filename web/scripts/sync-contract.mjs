import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const root = resolve(__dirname, '..', '..');
const src = resolve(root, 'docs', 'schema.json');
const dest = resolve(root, 'web', 'src', 'contract', 'schema.json');
mkdirSync(dirname(dest), { recursive: true });
const data = readFileSync(src, 'utf8');
writeFileSync(dest, data, 'utf8');
console.log(`synced schema.json -> ${dest} (${Buffer.byteLength(data)} bytes)`);
