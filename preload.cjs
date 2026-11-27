const { contextBridge, ipcRenderer } = require("electron");

contextBridge.exposeInMainWorld("goShortDesktop", {
  getAvailableBrowsers: () => ipcRenderer.invoke("goshort:get-available-browsers"),
  openInBrowser: (browserId, url) =>
    ipcRenderer.invoke("goshort:open-in-browser", browserId, url)
});
