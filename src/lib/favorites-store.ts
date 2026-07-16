"use client";

import { useMemo, useSyncExternalStore } from "react";

const KEY = "hdf-favorites";
const EVENT = "hdf:favorites";

function getSnapshot() {
  return window.localStorage.getItem(KEY) ?? "[]";
}

function getServerSnapshot() {
  return "[]";
}

function subscribe(callback: () => void) {
  window.addEventListener(EVENT, callback);
  window.addEventListener("storage", callback);
  return () => {
    window.removeEventListener(EVENT, callback);
    window.removeEventListener("storage", callback);
  };
}

export function useFavoriteIds() {
  const snapshot = useSyncExternalStore(subscribe, getSnapshot, getServerSnapshot);
  return useMemo(() => {
    try {
      return JSON.parse(snapshot) as string[];
    } catch {
      return [];
    }
  }, [snapshot]);
}

export function toggleFavorite(productId: string) {
  const current = new Set<string>();
  try {
    for (const id of JSON.parse(window.localStorage.getItem(KEY) ?? "[]") as string[]) current.add(id);
  } catch {
    // Ignore malformed local data and recreate the list.
  }
  if (current.has(productId)) current.delete(productId); else current.add(productId);
  window.localStorage.setItem(KEY, JSON.stringify([...current]));
  window.dispatchEvent(new Event(EVENT));
}
