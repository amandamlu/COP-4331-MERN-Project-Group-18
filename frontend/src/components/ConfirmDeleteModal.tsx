import { useEffect } from 'react';
import type { ApplicationData } from './ApplicationList';

interface ConfirmDeleteModalProps {
  application: ApplicationData;
  isDeleting: boolean;
  error: string | null;
  onConfirm: () => Promise<void>;
  onCancel: () => void;
}

/**
 * Confirmation modal shown before permanently deleting an application.
 */
function ConfirmDeleteModal({
  application,
  isDeleting,
  error,
  onConfirm,
  onCancel,
}: ConfirmDeleteModalProps) {
  useEffect(() => {
    function handleKeyDown(e: KeyboardEvent) {
      if (e.key === 'Escape' && !isDeleting) {
        onCancel();
      }
    }
    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, [isDeleting, onCancel]);

  return (
    <div
      className="app-modal-backdrop"
      role="dialog"
      aria-modal="true"
      aria-labelledby="confirm-delete-modal-title"
      onClick={(e) => {
        if (e.target === e.currentTarget && !isDeleting) {
          onCancel();
        }
      }}
    >
      <div className="confirm-modal-dialog card shadow-lg border-0 rounded-4">
        <div className="card-header bg-surface border-bottom d-flex justify-content-between align-items-center py-3 px-4 rounded-top-4">
          <h2 id="confirm-delete-modal-title" className="h5 fw-bold mb-0">
            <i className="bi bi-exclamation-triangle text-danger me-2"></i>
            Delete Application
          </h2>
          <button
            type="button"
            className="btn-close"
            aria-label="Close"
            onClick={onCancel}
            disabled={isDeleting}
          ></button>
        </div>

        <div className="card-body px-4 py-3">
          {error && (
            <div className="alert alert-danger py-2 small mb-3" role="alert">
              {error}
            </div>
          )}
          <p className="mb-0 text-secondary">
            Are you sure you want to delete{' '}
            <strong className="text-body">{application.company}</strong> —{' '}
            {application.role}? Any associated contacts will also be permanently
            deleted.
          </p>
        </div>

        <div className="card-footer bg-surface border-top d-flex justify-content-end gap-2 py-3 px-4 rounded-bottom-4">
          <button
            type="button"
            className="btn btn-outline-secondary btn-sm"
            onClick={onCancel}
            disabled={isDeleting}
          >
            Cancel
          </button>
          <button
            type="button"
            className="btn btn-danger btn-sm fw-semibold"
            onClick={() => void onConfirm()}
            disabled={isDeleting}
          >
            {isDeleting ? (
              <>
                <span
                  className="spinner-border spinner-border-sm me-1"
                  role="status"
                  aria-hidden="true"
                ></span>
                Deleting...
              </>
            ) : (
              'Delete Application'
            )}
          </button>
        </div>
      </div>
    </div>
  );
}

export default ConfirmDeleteModal;
