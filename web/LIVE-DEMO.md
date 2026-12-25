# GharSafe live presentation (Windows)

1. Keep MATLAB Online open. For automatic file delivery to Windows, install/sign in to MATLAB Drive Connector using the same account. Find the local synced copy of `GharSafe-Organized/matlab/output/results.json`.
2. Double-click `web/Start-GharSafe.bat`. It asks for that local **source** file path. Accept the suggested path only if it is correct. The launcher installs missing web dependencies, starts a local watcher and Vite, and opens the dashboard.
3. In MATLAB Online Command Window:

   ```matlab
   cd('/MATLAB Drive/GharSafe-Organized/matlab');
   GharSafe(fullfile(pwd,'output','results.json'));
   ```

4. Run any menu option 1–5 successfully. The menu exports a complete snapshot; Drive Connector transfers it, the watcher validates it, and the dashboard polls for it without manually reloading. Cloud sync delay is separate from the local polling interval.
5. Check the export timestamp and the imported timestamp. "MATLAB export synced" means the local source file passed contract validation and matches the displayed snapshot; it does not mean the MATLAB Online session is authenticated or running. Waiting/error/snapshot mode are not live success. An existing file can be an older export.
6. Stop both processes with Ctrl+C in the launcher console.

Without Drive Connector, manually download the MATLAB export and replace the source file in a watched local folder. It will update when that file changes. An extracted project zip by itself is not a live connection. You can also start with an explicit source path from a Windows command prompt:

```bat
Start-GharSafe.bat "D:\your-folder\matlab\output\results.json"
```

For installed MATLAB, pass the actual watched local source path to GharSafe. Do not point the watcher at the bundled web snapshot. MATLAB numerical models and results remain the source of truth; browser demo inputs are separate and do not overwrite genuine results.

Verification: `npm run build`, then `node scripts/test-live-sync.mjs`. The automated watcher test uses copies of an existing genuine export as fixtures; it does not initiate MATLAB Online.
