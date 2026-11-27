# GoShort!

GoShort! is a desktop shortcuts app. The Windows build wraps the existing app in Electron; the web interface, languages, search-engine preference, and saved custom shortcuts are kept with the app.

Click **Browser** in Quick launch to open the vertical chooser. Select Google, Bing, DuckDuckGo, Yahoo, Brave Search, or Ecosia; that engine is remembered and used when you press Enter in the search field. In the Windows app, a separate **Browser apps** list offers Firefox and Microsoft Edge only when they are detected as installed.

Drag the GoShort robot to move it; its position is saved on this device. Click or tap the robot to open help for keyboard shortcuts and adding or removing Quick Launch websites.

The approved GoShort! mark is used for the browser favicon and Windows app/installer icon. Open Graph and Twitter preview metadata use `assets/goshort-social.png`; for hosted link previews, point those image fields at its absolute public HTTPS URL. Google chooses when and how to show a favicon in search results, so appearance is not immediate or guaranteed.

## Run from source

Install Node.js, then run:

```powershell
npm ci
npm start
```

## Build for Windows

On Windows, run:

```powershell
npm ci
npm run dist
```

The `dist` folder contains an x64 NSIS installer with Start Menu and optional desktop shortcuts, plus a portable executable. The installer is per-user and does not require administrator privileges.

## Download from GitHub

The **GoShort Windows build** workflow can be run manually from the repository’s Actions tab; it builds both executables and makes them available as a workflow artifact. When a GitHub Release is published, the same workflow builds the Windows executables and attaches them to that release.

To prepare a release, push the project to GitHub, create a release from a version tag (for example, `v1.0.0`), and publish it. The workflow attaches the installer and portable app; users can then download them from the release page.

The Windows executables are currently unsigned. Windows may show a SmartScreen warning before installation or first launch.
