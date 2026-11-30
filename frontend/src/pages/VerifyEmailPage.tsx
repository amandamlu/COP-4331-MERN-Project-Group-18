import { useEffect, useRef, useState } from 'react';
import type { SubmitEvent } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import AuthLayout from '../components/AuthLayout';
import { API_BASE_URL } from '../config/api';

const VerifyEmailPage = () => {
  const [searchParams] = useSearchParams();
  const token = searchParams.get('token');

  const [status, setStatus] = useState<'idle' | 'verifying' | 'verified' | 'error'>(
    token ? 'verifying' : 'idle',
  );
  const [message, setMessage] = useState('');
  const [error, setError] = useState('');

  const [email, setEmail] = useState('');
  const [resendMessage, setResendMessage] = useState('');
  const [resendError, setResendError] = useState('');
  const [isSending, setIsSending] = useState(false);

  const verifiedTokenRef = useRef<string | null>(null);

  useEffect(() => {
    if (!token || verifiedTokenRef.current === token) {
      return;
    }
    verifiedTokenRef.current = token;

    async function verify() {
      setStatus('verifying');
      setError('');
      setMessage('');

      try {
        const response = await fetch(
          `${API_BASE_URL}/api/auth/verify-email?token=${encodeURIComponent(token!)}`,
        );
        const data = await response.json();

        if (response.ok) {
          setStatus('verified');
          setMessage(data.message || 'Email verified successfully!');
        } else {
          setStatus('error');
          setError(data.error || 'Verification link is invalid or expired.');
        }
      } catch {
        setStatus('error');
        setError('Unable to connect to the backend.');
      }
    }

    void verify();
  }, [token]);

  async function handleResend(e: SubmitEvent<HTMLFormElement>) {
    e.preventDefault();
    if (!email.trim()) {
      setResendError('Please enter your email address.');
      setResendMessage('');
      return;
    }

    setIsSending(true);
    setResendError('');
    setResendMessage('');

    try {
      const response = await fetch(`${API_BASE_URL}/api/auth/resend-verification`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ email: email.trim() }),
      });

      const data = await response.json();

      if (response.ok) {
        setResendMessage(
          data.message ||
            'If this email has an unverified account, a verification link will be sent.',
        );
      } else {
        setResendError(data.error || 'Unable to resend verification email.');
      }
    } catch {
      setResendError('Unable to connect to the backend.');
    } finally {
      setIsSending(false);
    }
  }

  const title =
    status === 'verifying'
      ? 'Verifying email'
      : status === 'verified'
        ? 'Email verified'
        : 'Verify your email';

  const subtitle =
    status === 'verifying'
      ? 'Confirming your verification link...'
      : status === 'verified'
        ? 'Your SPLINT account is ready to use.'
        : 'Enter your account email to receive a new verification link.';

  return (
    <AuthLayout title={title} subtitle={subtitle}>
      {status === 'verifying' && (
        <div className="d-flex align-items-center justify-content-center gap-2 py-3 text-secondary small">
          <div className="spinner-border spinner-border-sm text-primary" role="status">
            <span className="visually-hidden">Verifying email...</span>
          </div>
          <span>Checking verification token...</span>
        </div>
      )}

      {status === 'verified' && (
        <div>
          <div className="alert alert-success py-2 small mb-4" role="status">
            {message}
          </div>
          <Link to="/login" className="btn btn-primary w-100 fw-semibold">
            Continue to Sign In
          </Link>
        </div>
      )}

      {(status === 'idle' || status === 'error') && (
        <form onSubmit={handleResend}>
          {error && (
            <div className="alert alert-danger py-2 small mb-3" role="alert">
              {error}
            </div>
          )}

          {resendError && (
            <div className="alert alert-danger py-2 small mb-3" role="alert">
              {resendError}
            </div>
          )}

          {resendMessage && (
            <div className="alert alert-success py-2 small mb-3" role="status">
              {resendMessage}
            </div>
          )}

          <div className="mb-4">
            <label
              htmlFor="resendEmail"
              className="form-label small fw-semibold text-body"
            >
              Email Address
            </label>
            <input
              type="email"
              id="resendEmail"
              name="email"
              autoComplete="email"
              className="form-control"
              placeholder="Enter your email to resend link"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              required
            />
          </div>

          <button
            type="submit"
            className="btn btn-primary w-100 fw-semibold"
            disabled={isSending}
          >
            {isSending ? 'Sending...' : 'Resend Verification Email'}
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

export default VerifyEmailPage;
