import { useState } from 'react';
import type { SubmitEvent } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import AuthLayout from '../components/AuthLayout';
import { API_BASE_URL } from '../config/api';

const LoginPage = () => {
  const [login, setLogin] = useState('');
  const [password, setPassword] = useState('');
  const [message, setMessage] = useState('');
  const [error, setError] = useState('');
  const [isSubmitting, setIsSubmitting] = useState(false);
  const navigate = useNavigate();

  async function handleSubmit(e: SubmitEvent<HTMLFormElement>) {
    e.preventDefault();

    if (!login.trim() || !password.trim()) {
      setError('Please enter a valid username and password.');
      setMessage('');
      return;
    }

    setError('');
    setMessage('');
    setIsSubmitting(true);

    try {
      const response = await fetch(`${API_BASE_URL}/api/auth/login`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          login: login.trim(),
          password: password,
        }),
      });

      const data = await response.json();

      if (response.ok && typeof data.token === 'string') {
        sessionStorage.setItem('authToken', data.token);
        navigate('/dashboard');
      } else {
        setError(data.error || 'Login failed.');
      }
    } catch {
      setError('Unable to connect to the backend.');
    } finally {
      setIsSubmitting(false);
    }
  }

  return (
    <AuthLayout
      title="Sign in"
      subtitle="Track your internship applications and email updates."
    >
      <form onSubmit={handleSubmit}>
        {error && (
          <div className="alert alert-danger py-2 small mb-3" role="alert">
            {error}
          </div>
        )}

        {message && (
          <div className="alert alert-success py-2 small mb-3" role="status">
            {message}
          </div>
        )}

        <div className="mb-3">
          <label
            htmlFor="login"
            className="form-label small fw-semibold text-body"
          >
            Username or Email
          </label>
          <input
            type="text"
            id="login"
            name="login"
            autoComplete="username"
            className="form-control"
            placeholder="Enter username or email"
            value={login}
            onChange={(e) => setLogin(e.target.value)}
            required
          />
        </div>

        <div className="mb-4">
          <div className="d-flex justify-content-between align-items-center mb-1">
            <label
              htmlFor="password"
              className="form-label small fw-semibold text-body mb-0"
            >
              Password
            </label>
            <Link to="/reset-password" className="auth-link small">
              Forgot password?
            </Link>
          </div>
          <input
            type="password"
            id="password"
            name="password"
            autoComplete="current-password"
            className="form-control"
            placeholder="Enter password"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            required
          />
        </div>

        <button
          type="submit"
          className="btn btn-primary w-100 fw-semibold"
          disabled={isSubmitting}
        >
          {isSubmitting ? 'Signing in...' : 'Sign In'}
        </button>

        <div className="border-top pt-3 mt-4 text-center small text-secondary">
          <p className="mb-1">
            Don&apos;t have an account?{' '}
            <Link to="/register" className="auth-link">
              Create an account
            </Link>
          </p>
          <p className="mb-0">
            Need a verification link?{' '}
            <Link to="/verify-email" className="auth-link">
              Resend verification
            </Link>
          </p>
        </div>
      </form>
    </AuthLayout>
  );
};

export default LoginPage;
