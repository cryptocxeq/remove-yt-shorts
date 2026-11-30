(() => {
  "use strict";

  const defaults = { shorts: true, games: true };
  const root = document.documentElement;
  if (!root) return;

  const shortLinkSelector = 'a[href*="/shorts/"]';
  const gameLinkSelector = 'a[href*="/playables"], a[href*="/gaming"]';
  const itemSelector = [
    "ytd-rich-item-renderer",
    "ytd-video-renderer",
    "ytd-grid-video-renderer",
    "ytd-compact-video-renderer",
    "ytd-reel-item-renderer",
    "ytm-video-with-context-renderer",
    "ytm-rich-item-renderer",
    "ytd-rich-section-renderer",
    "ytd-shelf-renderer",
    "ytd-guide-entry-renderer",
    "ytd-mini-guide-entry-renderer"
  ].join(",");

  const shortItems = new Set();
  const gameItems = new Set();
  let settings = { ...defaults };

  const style = document.createElement("style");
  style.textContent = `
    [data-rys-hidden] { display: none !important; }

    html.rys-hide-shorts ytd-reel-shelf-renderer,
    html.rys-hide-shorts ytm-reel-shelf-renderer,
    html.rys-hide-shorts ytd-reel-item-renderer,
    html.rys-hide-shorts ytd-rich-shelf-renderer[is-shorts],
    html.rys-hide-shorts ytd-rich-section-renderer:has(ytd-rich-shelf-renderer[is-shorts]),
    html.rys-hide-shorts ytm-rich-section-renderer:has(ytm-reel-shelf-renderer),
    html.rys-hide-shorts grid-shelf-view-model,
    html.rys-hide-shorts yt-chip-cloud-chip-renderer[title="Shorts"],
    html.rys-hide-shorts ytd-guide-entry-renderer:has(a[title="Shorts"]),
    html.rys-hide-shorts ytd-mini-guide-entry-renderer:has(a[title="Shorts"]),
    html.rys-hide-shorts ytm-pivot-bar-item-renderer:has(.pivot-shorts),
    html.rys-hide-shorts yt-tab-shape[tab-title="Shorts"] { display: none !important; }

    html.rys-hide-games ytd-rich-section-renderer:has(ytd-mini-game-card-view-model),
    html.rys-hide-games ytd-rich-item-renderer:has(ytd-mini-game-card-view-model),
    html.rys-hide-games ytd-horizontal-card-list-renderer:has(ytd-mini-game-card-view-model),
    html.rys-hide-games ytd-mini-game-card-view-model,
    html.rys-hide-games ytd-game-details-renderer,
    html.rys-hide-games ytd-playables-shelf-renderer,
    html.rys-hide-games ytd-guide-entry-renderer:has(a[href="/playables"], a[href="/gaming"]),
    html.rys-hide-games ytd-mini-guide-entry-renderer:has(a[href="/playables"], a[href="/gaming"]) { display: none !important; }
  `;
  (document.head || root).append(style);

  function updateItems(items, enabled) {
    for (const item of items) {
      if (!item.isConnected) {
        items.delete(item);
        continue;
      }
      if (item.hasAttribute("data-rys-hidden") !== enabled) {
        item.toggleAttribute("data-rys-hidden", enabled);
      }
    }
  }

  function pruneItems(items) {
    for (const item of items) {
      if (!item.isConnected) items.delete(item);
    }
  }

  function updateSettings(nextSettings) {
    settings = { ...defaults, ...nextSettings };
    root.classList.toggle("rys-hide-shorts", settings.shorts);
    root.classList.toggle("rys-hide-games", settings.games);
    updateItems(shortItems, settings.shorts);
    updateItems(gameItems, settings.games);
    redirectShorts();
  }

  function markLinks(container) {
    if (!(container instanceof Element)) return;

    const links = [];
    if (container.matches(shortLinkSelector) || container.matches(gameLinkSelector)) {
      links.push(container);
    }
    links.push(...container.querySelectorAll(`${shortLinkSelector}, ${gameLinkSelector}`));

    for (const link of links) {
      const item = link.closest(itemSelector) || link;
      if (link.matches(shortLinkSelector)) {
        item.dataset.rysShort = "";
        shortItems.add(item);
        if (item.hasAttribute("data-rys-hidden") !== settings.shorts) {
          item.toggleAttribute("data-rys-hidden", settings.shorts);
        }
      }
      if (link.matches(gameLinkSelector)) {
        item.dataset.rysGame = "";
        gameItems.add(item);
        if (item.hasAttribute("data-rys-hidden") !== settings.games) {
          item.toggleAttribute("data-rys-hidden", settings.games);
        }
      }
    }
  }

  function redirectShorts() {
    if (!settings.shorts) return;
    const match = location.pathname.match(/^\/shorts\/([\w-]+)/);
    if (match) location.replace(`/watch?v=${match[1]}`);
  }

  updateSettings(defaults);
  chrome.storage.local.get(defaults, (stored) => updateSettings(stored));
  chrome.storage.onChanged.addListener((changes, area) => {
    if (area !== "local" || !Object.keys(changes).some((key) => key in defaults)) return;
    chrome.storage.local.get(defaults, (stored) => updateSettings(stored));
  });

  markLinks(root);
  let observerBatches = 0;
  new MutationObserver((records) => {
    for (const record of records) {
      for (const node of record.addedNodes) markLinks(node);
    }
    if (++observerBatches % 100 === 0) {
      pruneItems(shortItems);
      pruneItems(gameItems);
    }
  }).observe(root, { childList: true, subtree: true });

  document.addEventListener("yt-navigate-finish", redirectShorts);
  window.addEventListener("popstate", redirectShorts);
  redirectShorts();
})();

