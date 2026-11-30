import type { ReactNode } from 'react';
import { Link } from 'react-router-dom';
import ThemeToggle from './ThemeToggle';

interface AuthLayoutProps {
  title: string;
  subtitle?: string;
  wide?: boolean;
  children: ReactNode;
}

/**
 * Shared centered card layout matching SPLINT's visual system.
 */
function AuthLayout({ title, subtitle, wide = false, children }: AuthLayoutProps) {
  return (
    <div className="auth-page">
      <div className="auth-theme-toggle">
        <ThemeToggle />
      </div>

      <Link to="/login" className="splint-brand mb-4">
        <img
          src="/favicon.png"
          alt="SPLINT"
          className="splint-brand-logo"
        />
        <span>SPLINT</span>
      </Link>

      <main className={`auth-card ${wide ? 'auth-card-wide' : ''}`}>
        <div className="mb-4">
          <h1 className="h4 fw-bold text-body mb-1">{title}</h1>
          {subtitle && (
            <p className="text-secondary small mb-0">{subtitle}</p>
          )}
        </div>
        {children}
      </main>
    </div>
  );
}

export default AuthLayout;
