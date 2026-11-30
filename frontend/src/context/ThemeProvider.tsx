import { useCallback, useEffect, useMemo, useState, type ReactNode } from 'react';
import {
  BS_THEME_STORAGE_KEY,
  DEFAULT_THEME,
  THEMES,
  THEME_STORAGE_KEY,
  ThemeContext,
  getThemeDefinition,
  isValidTheme,
  type Theme,
} from './themeContext';

function readStoredTheme(): Theme {
  try {
    const saved = localStorage.getItem(THEME_STORAGE_KEY);
    return isValidTheme(saved) ? saved : DEFAULT_THEME;
  } catch {
    return DEFAULT_THEME;
  }
}

export function ThemeProvider({ children }: { children: ReactNode }) {
  const [theme, setThemeState] = useState<Theme>(readStoredTheme);
  const themeOption = useMemo(() => getThemeDefinition(theme), [theme]);

  useEffect(() => {
    document.documentElement.setAttribute('data-theme', theme);
    document.documentElement.setAttribute('data-bs-theme', themeOption.bsTheme);
    try {
      localStorage.setItem(THEME_STORAGE_KEY, theme);
      localStorage.setItem(BS_THEME_STORAGE_KEY, themeOption.bsTheme);
    } catch {
      // Ignore storage write failures
    }
  }, [theme, themeOption.bsTheme]);

  const setTheme = useCallback((next: Theme) => {
    if (isValidTheme(next)) {
      setThemeState(next);
    }
  }, []);

  const toggleTheme = useCallback(() => {
    setThemeState((prev) => {
      const currentIndex = THEMES.findIndex((entry) => entry.id === prev);
      const nextIndex = (currentIndex + 1) % THEMES.length;
      return THEMES[nextIndex].id;
    });
  }, []);

  const value = useMemo(
    () => ({
      theme,
      themeOption,
      themes: THEMES,
      setTheme,
      toggleTheme,
    }),
    [theme, themeOption, setTheme, toggleTheme],
  );

  return (
    <ThemeContext.Provider value={value}>{children}</ThemeContext.Provider>
  );
}
