"use strict";

const defaults = { shorts: true, games: true };
const controls = [...document.querySelectorAll("input[data-key]")];
const status = document.querySelector("#status");
let statusTimer;

function showStatus(message) {
  status.textContent = message;
  window.clearTimeout(statusTimer);
  if (message) statusTimer = window.setTimeout(() => { status.textContent = ""; }, 1200);
}

chrome.storage.local.get(defaults, (stored) => {
  if (chrome.runtime.lastError) {
    showStatus("Could not load settings");
    return;
  }

  for (const control of controls) {
    const key = control.dataset.key;
    control.checked = Boolean(stored[key]);
    control.addEventListener("change", () => {
      chrome.storage.local.set({ [key]: control.checked }, () => {
        showStatus(chrome.runtime.lastError ? "Could not save" : "Saved");
      });
    });
  }
});

