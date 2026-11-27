const { app, BrowserWindow, ipcMain, shell } = require("electron");
const { execFileSync, spawn } = require("node:child_process");
const { existsSync } = require("node:fs");
const path = require("node:path");

const browserDefinitions = {
  firefox: {
    executable: "firefox.exe",
    installPath: path.join("Mozilla Firefox", "firefox.exe")
  },
  edge: {
    executable: "msedge.exe",
    installPath: path.join("Microsoft", "Edge", "Application", "msedge.exe")
  }
};

function findBrowserExecutable(browserId) {
  if (!Object.prototype.hasOwnProperty.call(browserDefinitions, browserId)) return null;
  const definition = browserDefinitions[browserId];
  if (!definition || process.platform !== "win32") return null;

  const roots = [
    process.env.ProgramFiles,
    process.env["ProgramFiles(x86)"],
    process.env.LOCALAPPDATA
  ].filter(Boolean);
  const candidates = roots.map(root => path.join(root, definition.installPath));

  for (const directory of (process.env.PATH || "").split(path.delimiter)) {
    if (directory) candidates.push(path.join(directory, definition.executable));
  }

  for (const candidate of candidates) {
    if (existsSync(candidate)) return candidate;
  }

  const registryPaths = [
    `HKCU\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\App Paths\\${definition.executable}`,
    `HKLM\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\App Paths\\${definition.executable}`,
    `HKLM\\SOFTWARE\\WOW6432Node\\Microsoft\\Windows\\CurrentVersion\\App Paths\\${definition.executable}`
  ];

  for (const registryPath of registryPaths) {
    try {
      const output = execFileSync("reg.exe", ["query", registryPath, "/ve"], {
        encoding: "utf8",
        windowsHide: true,
        stdio: ["ignore", "pipe", "ignore"]
      });
      const value = output.match(/REG_SZ\s+(.+)/i);
      if (value) {
        const executable = value[1].trim().replace(/^"([^"]+)"$/, "$1");
        if (existsSync(executable)) return executable;
      }
    } catch (error) {
      if (error.code !== "ENOENT" && error.status !== 1) {
        console.error(`Could not check browser registry path ${registryPath}:`, error);
      }
    }
  }

  return null;
}

ipcMain.handle("goshort:get-available-browsers", () => {
  return Object.keys(browserDefinitions).map(browserId => ({
    id: browserId,
    installed: Boolean(findBrowserExecutable(browserId))
  }));
});

ipcMain.handle("goshort:open-in-browser", (_event, browserId, url) => {
  const executable = findBrowserExecutable(browserId);
  if (!executable) throw new Error("The requested browser is not installed.");

  const targetUrl = new URL(url);
  if (targetUrl.protocol !== "http:" && targetUrl.protocol !== "https:") {
    throw new Error("Only HTTP and HTTPS links can be opened.");
  }

  return new Promise((resolve, reject) => {
    const browserProcess = spawn(executable, [targetUrl.href], {
      detached: true,
      stdio: "ignore",
      windowsHide: true
    });
    browserProcess.once("error", reject);
    browserProcess.once("spawn", () => {
      browserProcess.unref();
      resolve(true);
    });
  });
});

function createWindow() {
  const window = new BrowserWindow({
    width: 1200,
    height: 800,
    minWidth: 360,
    minHeight: 560,
    backgroundColor: "#101522",
    webPreferences: {
      nodeIntegration: false,
      contextIsolation: true,
      sandbox: true,
      preload: path.join(__dirname, "preload.cjs")
    }
  });

  window.webContents.setWindowOpenHandler(({ url }) => {
    const externalUrl = new URL(url);
    if (externalUrl.protocol === "http:" || externalUrl.protocol === "https:") {
      shell.openExternal(externalUrl.href).catch(error => {
        console.error("Could not open external link:", error);
      });
    }
    return { action: "deny" };
  });

  window.loadFile(path.join(__dirname, "index.html")).catch(error => {
    console.error("Could not load GoShort!:", error);
  });
}

app.whenReady().then(() => {
  app.setAppUserModelId("com.goshort.desktop");
  createWindow();

  app.on("activate", () => {
    if (BrowserWindow.getAllWindows().length === 0) createWindow();
  });
});

app.on("window-all-closed", () => {
  if (process.platform !== "darwin") app.quit();
});
