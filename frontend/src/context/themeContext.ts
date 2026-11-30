import { createContext, useContext } from 'react';

export type BootstrapThemeBase = 'light' | 'dark';

export interface ThemeDefinition {
  readonly id: string;
  readonly label: string;
  readonly icon: string;
  /** Bootstrap 5.3 color scheme base ('light' or 'dark') for native controls. */
  readonly bsTheme: BootstrapThemeBase;
  /** Preview swatch color shown in the multi-theme picker menu. */
  readonly swatch: string;
}

/**
 * Central registry of available SPLINT themes.
 *
 * To add a new theme:
 * 1. Add an entry to this array (ThemeToggle automatically switches to a
 *    theme picker menu when 3+ themes are registered).
 * 2. Add a matching `:root[data-theme="<id>"]` token block in `src/index.css`.
 */
export const THEMES = [
  {
    id: 'light',
    label: 'Light',
    icon: 'bi-sun',
    bsTheme: 'light',
    swatch: '#f8fafc',
  },
  {
    id: 'dark',
    label: 'Dark',
    icon: 'bi-moon',
    bsTheme: 'dark',
    swatch: '#0f172a',
  },
  {
    id: 'wood',
    label: 'Wood Grain',
    icon: 'bi-tree',
    bsTheme: 'light',
    swatch: '#795238',
  },
] as const satisfies readonly ThemeDefinition[];

export type Theme = (typeof THEMES)[number]['id'];

export const DEFAULT_THEME: Theme = 'light';
export const THEME_STORAGE_KEY = 'splint-theme';
export const BS_THEME_STORAGE_KEY = 'splint-bs-theme';

export function isValidTheme(value: string | null): value is Theme {
  return THEMES.some((entry) => entry.id === value);
}

export function getThemeDefinition(id: Theme): ThemeDefinition {
  return THEMES.find((entry) => entry.id === id) ?? THEMES[0];
}

export interface ThemeContextValue {
  theme: Theme;
  themeOption: ThemeDefinition;
  themes: readonly ThemeDefinition[];
  setTheme: (theme: Theme) => void;
  toggleTheme: () => void;
}

export const ThemeContext = createContext<ThemeContextValue | null>(null);

export function useTheme(): ThemeContextValue {
  const ctx = useContext(ThemeContext);
  if (!ctx) {
    throw new Error('useTheme must be used within a ThemeProvider');
  }
  return ctx;
}
