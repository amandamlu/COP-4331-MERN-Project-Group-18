import { useEffect, useRef, useState } from 'react';
import { useTheme, type Theme } from '../context/themeContext';

function ThemeToggle() {
  const { theme, themeOption, themes, setTheme, toggleTheme } = useTheme();
  const [isOpen, setIsOpen] = useState(false);
  const menuRef = useRef<HTMLDivElement | null>(null);

  useEffect(() => {
    if (!isOpen) return;

    function handlePointerDown(e: MouseEvent) {
      if (menuRef.current && !menuRef.current.contains(e.target as Node)) {
        setIsOpen(false);
      }
    }

    function handleKeyDown(e: KeyboardEvent) {
      if (e.key === 'Escape') {
        setIsOpen(false);
      }
    }

    document.addEventListener('mousedown', handlePointerDown);
    document.addEventListener('keydown', handleKeyDown);
    return () => {
      document.removeEventListener('mousedown', handlePointerDown);
      document.removeEventListener('keydown', handleKeyDown);
    };
  }, [isOpen]);

  // With 2 themes, keep a crisp 1-click toggle button.
  if (themes.length <= 2) {
    const nextOption =
      themes.find((entry) => entry.id !== theme) ?? themeOption;
    const label = `Switch to ${nextOption.label.toLowerCase()} mode`;

    return (
      <button
        type="button"
        className="btn btn-outline-secondary btn-sm d-inline-flex align-items-center justify-content-center theme-toggle-btn"
        onClick={toggleTheme}
        aria-label={label}
        title={label}
      >
        <i className={`bi ${nextOption.icon}`} aria-hidden="true"></i>
      </button>
    );
  }

  // With 3+ themes, automatically render a compact theme picker menu.
  return (
    <div className="theme-picker position-relative" ref={menuRef}>
      <button
        type="button"
        className="btn btn-outline-secondary btn-sm d-inline-flex align-items-center justify-content-center theme-toggle-btn"
        onClick={() => setIsOpen((prev) => !prev)}
        aria-label={`Theme: ${themeOption.label}`}
        aria-expanded={isOpen}
        aria-haspopup="menu"
        title={`Theme: ${themeOption.label}`}
      >
        <i className={`bi ${themeOption.icon}`} aria-hidden="true"></i>
      </button>

      {isOpen && (
        <div
          className="theme-picker-menu shadow-sm rounded-3 py-1"
          role="menu"
          aria-label="Choose theme"
        >
          {themes.map((option) => {
            const isSelected = option.id === theme;
            return (
              <button
                key={option.id}
                type="button"
                role="menuitemradio"
                aria-checked={isSelected}
                className={`theme-picker-item d-flex align-items-center gap-2 w-100 ${
                  isSelected ? 'active' : ''
                }`}
                onClick={() => {
                  setTheme(option.id as Theme);
                  setIsOpen(false);
                }}
              >
                <span
                  className="theme-picker-swatch"
                  style={{ backgroundColor: option.swatch }}
                  aria-hidden="true"
                ></span>
                <i className={`bi ${option.icon}`} aria-hidden="true"></i>
                <span className="flex-grow-1 text-start">{option.label}</span>
                {isSelected && (
                  <i className="bi bi-check2 text-primary" aria-hidden="true"></i>
                )}
              </button>
            );
          })}
        </div>
      )}
    </div>
  );
}

export default ThemeToggle;
