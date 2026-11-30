import type { ReactNode } from 'react';
import { Link } from 'react-router-dom';

interface AuthLayoutProps {
  title: string;
  subtitle?: string;
  wide?: boolean;
  children: ReactNode;
}

/**
 * Shared centered card layout matching SPLINT's clean light visual system.
 */
function AuthLayout({ title, subtitle, wide = false, children }: AuthLayoutProps) {
  return (
    <div className="auth-page">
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
          <h1 className="h4 fw-bold text-dark mb-1">{title}</h1>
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
