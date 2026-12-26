# GharSafe V2 live presentation (Windows)

1. Install MATLAB Drive Connector and sign in to the same MathWorks account as MATLAB Online. Leave the Connector running.
2. Double-click `web/Start-GharSafe.bat`. It installs missing dependencies, starts the automatic watcher and opens the dashboard at http://127.0.0.1:4173.
3. In MATLAB Online, run:

   ```matlab
   cd('/MATLAB Drive/GharSafeV2/matlab');
   GharSafe
   ```

4. Select any menu option 1–5 with default or custom values. GharSafe automatically exports a complete snapshot. The Connector mirrors it to Windows; the worker validates and imports it; the browser polls automatically.
5. Confirm that the displayed export timestamp and numerical values change after the run. Waiting, invalid export, and snapshot mode are not successful live sync. Connector transfer delay is separate from the local polling interval.

The launcher automatically finds V2 in the standard MATLAB Drive folder (under the user's home or Documents). It follows the existing MATLAB menu's output location: `GharSafeV2/web/public/data/results.json` if the web data folder exists, otherwise `GharSafeV2/matlab/results.json`. It never silently imports the old local checkout's output folder. For nonstandard Connector installations, set `GHARSAFE_MATLAB_DRIVE` once to the actual synced drive root. No per-run copying, path entry or browser reload is needed after the Connector is configured.

Ctrl+C stops the launcher. MATLAB computation is independent of the web server. The browser performs no numerical simulation. The local fixture tests do not prove that MATLAB Online is authenticated or that the actual Connector is syncing.

Verification: `npm run build`, then `node scripts/test-live-sync.mjs`.
