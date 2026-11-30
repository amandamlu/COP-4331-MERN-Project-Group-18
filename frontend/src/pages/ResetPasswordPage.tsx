import { useState } from 'react';
import type { SubmitEvent } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import AuthLayout from '../components/AuthLayout';
import { API_BASE_URL } from '../config/api';

const ResetPasswordPage = () => {
  const [searchParams] = useSearchParams();
  const token = searchParams.get('token');

  const [email, setEmail] = useState('');
  const [newPassword, setNewPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [message, setMessage] = useState('');
  const [error, setError] = useState('');
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [resetComplete, setResetComplete] = useState(false);

  async function handleRequestLink(e: SubmitEvent<HTMLFormElement>) {
    e.preventDefault();

    if (!email.trim()) {
      setError('Please enter your email address.');
      setMessage('');
      return;
    }

    setIsSubmitting(true);
    setError('');
    setMessage('');

    try {
      const response = await fetch(`${API_BASE_URL}/api/auth/forgot-password`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ email: email.trim() }),
      });

      const data = await response.json();

      if (response.ok) {
        setMessage(
          data.message ||
            'If an account exists with this email, a password reset link will be sent.',
        );
      } else {
        setError(data.error || 'Unable to request password reset.');
      }
    } catch {
      setError('Unable to connect to the backend.');
    } finally {
      setIsSubmitting(false);
    }
  }

  async function handleResetPassword(e: SubmitEvent<HTMLFormElement>) {
    e.preventDefault();

    if (!newPassword || newPassword.length < 8) {
      setError('Password must be at least 8 characters.');
      setMessage('');
      return;
    }

    if (newPassword !== confirmPassword) {
      setError('Passwords do not match.');
      setMessage('');
      return;
    }

    setIsSubmitting(true);
    setError('');
    setMessage('');

    try {
      const response = await fetch(`${API_BASE_URL}/api/auth/reset-password`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          token,
          newPassword,
        }),
      });

      const data = await response.json();

      if (response.ok) {
        setResetComplete(true);
        setMessage(data.message || 'Password reset successfully!');
      } else {
        setError(data.error || 'Password reset link is invalid or expired.');
      }
    } catch {
      setError('Unable to connect to the backend.');
    } finally {
      setIsSubmitting(false);
    }
  }

  const title = !token
    ? 'Reset password'
    : resetComplete
      ? 'Password updated'
      : 'Choose a new password';

  const subtitle = !token
    ? "Enter your account email and we'll send you a password reset link."
    : resetComplete
      ? 'Your password has been reset.'
      : 'Enter a new password of at least 8 characters for your account.';

  return (
    <AuthLayout title={title} subtitle={subtitle}>
      {!token ? (
        <form onSubmit={handleRequestLink}>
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

          <div className="mb-4">
            <label
              htmlFor="resetEmail"
              className="form-label small fw-semibold text-dark"
            >
              Email Address
            </label>
            <input
              type="email"
              id="resetEmail"
              name="email"
              autoComplete="email"
              className="form-control"
              placeholder="Enter your account email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              required
            />
          </div>

          <button
            type="submit"
            className="btn btn-primary w-100 fw-semibold"
            disabled={isSubmitting}
          >
            {isSubmitting ? 'Sending...' : 'Send Reset Link'}
          </button>

          <div className="border-top pt-3 mt-4 text-center small text-secondary">
            <Link to="/login" className="auth-link">
              Back to sign in
            </Link>
          </div>
        </form>
      ) : resetComplete ? (
        <div>
          <div className="alert alert-success py-2 small mb-4" role="status">
            {message}
          </div>
          <Link to="/login" className="btn btn-primary w-100 fw-semibold">
            Sign In with New Password
          </Link>
        </div>
      ) : (
        <form onSubmit={handleResetPassword}>
          <input
            type="text"
            name="username"
            autoComplete="username"
            className="visually-hidden"
            tabIndex={-1}
            aria-hidden="true"
            readOnly
            value=""
          />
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
              htmlFor="newPassword"
              className="form-label small fw-semibold text-dark"
            >
              New Password
            </label>
            <input
              type="password"
              id="newPassword"
              name="newPassword"
              autoComplete="new-password"
              className="form-control"
              placeholder="At least 8 characters"
              value={newPassword}
              onChange={(e) => setNewPassword(e.target.value)}
              required
            />
          </div>

          <div className="mb-4">
            <label
              htmlFor="confirmNewPassword"
              className="form-label small fw-semibold text-dark"
            >
              Confirm New Password
            </label>
            <input
              type="password"
              id="confirmNewPassword"
              name="confirmNewPassword"
              autoComplete="new-password"
              className="form-control"
              placeholder="Re-enter new password"
              value={confirmPassword}
              onChange={(e) => setConfirmPassword(e.target.value)}
              required
            />
          </div>

          <button
            type="submit"
            className="btn btn-primary w-100 fw-semibold"
            disabled={isSubmitting}
          >
            {isSubmitting ? 'Saving...' : 'Reset Password'}
          </button>

          <div className="border-top pt-3 mt-4 text-center small text-secondary">
            <Link to="/login" className="auth-link">
              Back to sign in
            </Link>
          </div>
        </form>
      )}
    </AuthLayout>
  );
};

export default ResetPasswordPage;
