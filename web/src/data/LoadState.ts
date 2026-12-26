import type { Results } from '../contract/branded.generated';

/** UI load state for the single validated MATLAB export. */
export type LoadState =
  | { status: 'loading' }
  | { status: 'missing'; message: string }
  | { status: 'invalid'; message: string; issues: string[] }
  | { status: 'network-error'; message: string }
  | { status: 'ready'; data: Results; source: string };
