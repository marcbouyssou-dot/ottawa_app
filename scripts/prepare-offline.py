"""Generate the PWA precache from the release output. Only static assets are cached."""
from hashlib import sha256
import json
from pathlib import Path

root = Path("build/web")
files = sorted({
    *root.glob("*.js"),
    root / "index.html",
    root / "manifest.json",
    root / "favicon.png",
    root / "canvaskit/canvaskit.js",
    root / "canvaskit/canvaskit.wasm",
    *(path for directory in ("assets", "icons", "font-fallback")
      for path in (root / directory).rglob("*") if path.is_file()),
} - {root / "ottawa-offline.js", root / "flutter_service_worker.js"})
paths = [path.relative_to(root).as_posix() for path in files]
digest = sha256()
for path in files:
    digest.update(path.relative_to(root).as_posix().encode())
    digest.update(path.read_bytes())

template = Path("scripts/ottawa-offline.js").read_text()
(root / "ottawa-offline.js").write_text(
    template.replace("__VERSION__", digest.hexdigest()[:16])
    .replace("__ASSETS__", json.dumps(paths))
)
