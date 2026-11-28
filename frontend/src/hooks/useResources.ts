import { useState, useEffect, useCallback } from 'react';
import { apiFetch, ApiError } from '../services/apiClient';
import type {
  ResourceCategory,
  ResourceItem,
  ResourcesResponse,
} from '../types/resource';

/**
 * Fetches curated internship resources from GET /api/resources with debounced
 * search and immediate category filtering.
 */
export function useResources(
  category: ResourceCategory | 'All',
  searchQuery: string,
) {
  const [debouncedQuery, setDebouncedQuery] = useState(searchQuery);
  const [resources, setResources] = useState<ResourceItem[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [reloadTick, setReloadTick] = useState(0);
  const [loadedKey, setLoadedKey] = useState<string | null>(null);

  useEffect(() => {
    const timer = window.setTimeout(() => {
      setDebouncedQuery(searchQuery);
    }, 250);
    return () => window.clearTimeout(timer);
  }, [searchQuery]);

  const currentKey = `${category}::${debouncedQuery.trim()}::${reloadTick}`;
  const isLoading = loadedKey !== currentKey;

  const refreshResources = useCallback(() => {
    setReloadTick((n) => n + 1);
  }, []);

  useEffect(() => {
    const controller = new AbortController();

    async function fetchResources() {
      const params = new URLSearchParams();
      if (category !== 'All') {
        params.set('category', category);
      }
      if (debouncedQuery.trim()) {
        params.set('q', debouncedQuery.trim());
      }
      const qs = params.toString();
      const path = `/api/resources${qs ? `?${qs}` : ''}`;

      try {
        const res = await apiFetch<ResourcesResponse>(path, {
          signal: controller.signal,
        });
        if (controller.signal.aborted) return;
        setResources(res.resources || []);
        setError(null);
        setLoadedKey(currentKey);
      } catch (err) {
        if (err instanceof DOMException && err.name === 'AbortError') return;
        if (controller.signal.aborted) return;
        setError(
          err instanceof ApiError
            ? err.message
            : 'Unable to load resources.',
        );
        setLoadedKey(currentKey);
      }
    }

    void fetchResources();

    return () => {
      controller.abort();
    };
  }, [category, debouncedQuery, currentKey]);

  return {
    resources,
    isLoading,
    error,
    refreshResources,
  };
}
