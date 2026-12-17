/* Single source of truth for the app cards and their download links. */
window.ZEUGS_APPS = [
  {
    name: "Draw",
    slug: "draw",
    assetUrlTemplate: "https://github.com/sebakri/zeugs/releases/download/draw-v{version}/Draw_{version}_universal.dmg",
    description: "A whiteboard and sketch workspace.",
    icon: "assets/draw.png",
    status: "Available",
    released: true,
    releaseUrl: "https://github.com/sebakri/zeugs/releases",
    downloadLabel: "Download for macOS",
    detail: "Universal DMG",
    version: "0.4.0"
  },
  {
    name: "Table",
    slug: "table",
    assetUrlTemplate: "https://github.com/sebakri/zeugs/releases/download/table-v{version}/Table_{version}_universal.dmg",
    description: "A Bigtable viewer for local and remote instances.",
    icon: "assets/table.png",
    status: "Available",
    released: true,
    releaseUrl: "https://github.com/sebakri/zeugs/releases",
    downloadLabel: "Download for macOS",
    detail: "Universal DMG",
    version: "0.2.0"
  },
  {
    name: "pdf",
    slug: "pdf",
    assetUrlTemplate: "https://github.com/sebakri/zeugs/releases/download/pdf-v{version}/Pdf_{version}_universal.dmg",
    description: "A lightweight PDF editor.",
    icon: "assets/pdf.png",
    status: "Available",
    released: true,
    releaseUrl: "https://github.com/sebakri/zeugs/releases",
    downloadLabel: "Download for macOS",
    detail: "Universal DMG",
    version: "0.1.0"
  },
  {
    name: "note",
    slug: "note",
    assetUrlTemplate: "https://github.com/sebakri/zeugs/releases/download/note-v{version}/Note_{version}_universal.dmg",
    description: "A note-taking app for Markdown notes and Excalidraw drawings on disk.",
    icon: "assets/note.png",
    status: "Available",
    released: true,
    releaseUrl: "https://github.com/sebakri/zeugs/releases",
    downloadLabel: "Download for macOS",
    detail: "Universal DMG",
    version: "0.3.0"
  },
  {
    name: "sweep",
    slug: "sweep",
    assetUrlTemplate: "https://github.com/sebakri/zeugs/releases/download/sweep-v{version}/Sweep_{version}_universal.dmg",
    description: "A disk cleaner for caches, models, VMs, and node_modules.",
    icon: "assets/sweep.png",
    status: "Not released yet",
    released: false
  },
  {
    name: "clock",
    slug: "clock",
    assetUrlTemplate: "https://github.com/sebakri/zeugs/releases/download/clock-v{version}/Clock_{version}_universal.dmg",
    description: "A local time tracker for you and for AI agents.",
    icon: "assets/clock.png",
    status: "Not released yet",
    released: false
  }
];
