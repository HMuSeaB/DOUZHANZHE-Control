/**
 * Window / page visibility helper.
 * Listens to both browser `visibilitychange` (`document.hidden`) and
 * Shell's `dz-visibility` custom event, keeping `html.dz-paused` in sync.
 */

let _hidden = typeof document !== "undefined" ? Boolean(document.hidden) : false;
let _initialized = false;
const _listeners = new Set();

function syncPausedClass(hidden) {
  if (typeof document === "undefined") return;
  document.documentElement?.classList?.toggle("dz-paused", hidden);
}

function setHidden(nextHidden) {
  const hidden = Boolean(nextHidden);
  syncPausedClass(hidden);
  if (hidden === _hidden) return;
  _hidden = hidden;
  for (const fn of _listeners) {
    try { fn(_hidden); } catch (e) { console.error("[visibility] listener error:", e); }
  }
}

function parseDzVisibility(e) {
  const d = e?.detail;
  if (d != null && typeof d === "object") {
    if ("hidden" in d) return Boolean(d.hidden);
    if ("visible" in d) return !d.visible;
  } else if (typeof d === "boolean") {
    return !d;
  }
  return typeof document !== "undefined" ? Boolean(document.hidden) : false;
}

export function initVisibility() {
  if (typeof document === "undefined") return;
  if (!_initialized) {
    _initialized = true;
    _hidden = Boolean(document.hidden);
    document.addEventListener("visibilitychange", () => {
      setHidden(Boolean(document.hidden));
    });
    const onDzVisibility = (e) => setHidden(parseDzVisibility(e));
    document.addEventListener("dz-visibility", onDzVisibility);
    if (typeof window !== "undefined") {
      window.addEventListener("dz-visibility", onDzVisibility);
    }
  }
  syncPausedClass(_hidden);
}

export function isPageHidden() {
  return _hidden;
}

export function subscribeVisibility(fn) {
  initVisibility();
  _listeners.add(fn);
  return () => {
    _listeners.delete(fn);
  };
}

initVisibility();
