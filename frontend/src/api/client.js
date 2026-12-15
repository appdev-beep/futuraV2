// src/api/client.js
const API_BASE_URL = import.meta.env.VITE_API_BASE_URL;

if (!API_BASE_URL) {
  throw new Error("VITE_API_BASE_URL is not defined");
}

export async function apiRequest(path, options = {}) {
  const token = localStorage.getItem("token");

  const headers = {
    "Content-Type": "application/json",
    ...(options.headers || {})
  };

  if (token) {
    headers["Authorization"] = `Bearer ${token}`;
  }

  const res = await fetch(`${API_BASE_URL}${path}`, {
    ...options,
    headers
  });

  if (!res.ok) {
    let message = "Request failed";
    try {
      const errBody = await res.json();
      message = errBody.message || message;
    } catch (_) {}
    const error = new Error(message);
    error.status = res.status;
    throw error;
  }

  if (res.status === 204) return null;
  return res.json();
}

/**
 * Uploaded files (/uploads/...) are only served with the login token, which a plain
 * <a href> cannot send. This intercepts clicks on links to them anywhere in the app,
 * fetches the file with the token and opens it in a new tab. Call once at startup.
 */
export function installProtectedFileLinks() {
  const prefix = new URL(`${API_BASE_URL.replace(/\/+$/, '')}/uploads/`, window.location.href).href;

  async function open(e) {
    if (e.defaultPrevented) return;
    if (e.type === 'click' && e.button !== 0) return;
    if (e.type === 'auxclick' && e.button !== 1) return;
    const link = e.target instanceof Element ? e.target.closest('a[href]') : null;
    if (!link || !link.href.startsWith(prefix)) return;

    e.preventDefault();
    // Open the tab now, while the click still counts as a user action (avoids popup blockers).
    const tab = window.open('', '_blank');
    try {
      const res = await fetch(link.href, {
        headers: { Authorization: `Bearer ${localStorage.getItem('token') || ''}` },
      });
      if (!res.ok) {
        throw new Error(
          res.status === 401
            ? 'Your session has expired. Please log in again to open this file.'
            : `The file could not be opened (error ${res.status}).`
        );
      }
      const url = URL.createObjectURL(await res.blob());
      if (tab) tab.location.href = url;
      else window.location.href = url;
      setTimeout(() => URL.revokeObjectURL(url), 60_000);
    } catch (err) {
      tab?.close();
      alert(err.message);
    }
  }

  document.addEventListener('click', open);
  document.addEventListener('auxclick', open);
}
