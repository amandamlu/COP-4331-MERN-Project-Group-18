import { useState, useEffect, type FormEvent } from 'react';
import type { ApplicationData } from './ApplicationList';
import type { SaveApplicationInput } from '../hooks/useDashboardApplications';
import { APPLICATION_STATUSES } from '../types/emailImport';

interface ApplicationFormModalProps {
  initialApplication: ApplicationData | null;
  isSaving: boolean;
  error: string | null;
  onClearError: () => void;
  onSave: (payload: SaveApplicationInput, editingId: string | null) => Promise<void>;
  onClose: () => void;
}

/**
 * Modal dialog for creating or editing a single internship application.
 */
function ApplicationFormModal({
  initialApplication,
  isSaving,
  error,
  onClearError,
  onSave,
  onClose,
}: ApplicationFormModalProps) {
  const isEditing = initialApplication !== null;

  const [company, setCompany] = useState(initialApplication?.company ?? '');
  const [role, setRole] = useState(initialApplication?.role ?? '');
  const [location, setLocation] = useState(initialApplication?.location ?? '');
  const [status, setStatus] = useState(initialApplication?.status ?? 'Applied');
  const [salaryHourly, setSalaryHourly] = useState(
    initialApplication?.salaryHourly ?? '',
  );
  const [dateApplied, setDateApplied] = useState(
    initialApplication?.dateApplied ?? '',
  );

  useEffect(() => {
    function handleKeyDown(e: KeyboardEvent) {
      if (e.key === 'Escape' && !isSaving) {
        onClose();
      }
    }
    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, [isSaving, onClose]);

  async function handleSubmit(e: FormEvent) {
    e.preventDefault();
    await onSave(
      {
        company,
        role,
        location,
        status,
        salaryHourly,
        dateApplied,
      },
      initialApplication?.id ?? null,
    );
  }

  return (
    <div
      className="app-modal-backdrop"
      role="dialog"
      aria-modal="true"
      aria-labelledby="app-form-modal-title"
      onClick={(e) => {
        if (e.target === e.currentTarget && !isSaving) {
          onClose();
        }
      }}
    >
      <div className="app-modal-dialog card shadow-lg border-0 rounded-4">
        <div className="card-header bg-surface border-bottom d-flex justify-content-between align-items-center py-3 px-4 rounded-top-4">
          <h2 id="app-form-modal-title" className="h5 fw-bold mb-0">
            <i
              className={`bi ${
                isEditing ? 'bi-pencil-square' : 'bi-plus-circle'
              } text-primary me-2`}
            ></i>
            {isEditing ? 'Edit Application' : 'Add Application'}
          </h2>
          <button
            type="button"
            className="btn-close"
            aria-label="Close"
            onClick={onClose}
            disabled={isSaving}
          ></button>
        </div>

        <form onSubmit={(e) => void handleSubmit(e)}>
          <div className="card-body px-4 py-3 app-modal-body">
            {error && (
              <div
                className="alert alert-danger d-flex align-items-center justify-content-between gap-2 fade show py-2 px-3 small mb-3"
                role="alert"
              >
                <span>{error}</span>
                <button
                  type="button"
                  className="btn-close flex-shrink-0"
                  aria-label="Dismiss error"
                  onClick={onClearError}
                ></button>
              </div>
            )}

            <div className="row g-3 mb-3">
              <div className="col-md-6">
                <label
                  htmlFor="app-form-company"
                  className="form-label small fw-semibold"
                >
                  Company <span className="text-danger">*</span>
                </label>
                <input
                  id="app-form-company"
                  name="company"
                  type="text"
                  className="form-control"
                  placeholder="e.g. NVIDIA"
                  value={company}
                  onChange={(e) => setCompany(e.target.value)}
                  required
                  autoFocus
                />
              </div>

              <div className="col-md-6">
                <label
                  htmlFor="app-form-role"
                  className="form-label small fw-semibold"
                >
                  Role <span className="text-danger">*</span>
                </label>
                <input
                  id="app-form-role"
                  name="role"
                  type="text"
                  className="form-control"
                  placeholder="e.g. Software Intern"
                  value={role}
                  onChange={(e) => setRole(e.target.value)}
                  required
                />
              </div>
            </div>

            <div className="row g-3">
              <div className="col-md-6">
                <label
                  htmlFor="app-form-location"
                  className="form-label small fw-semibold"
                >
                  Location
                </label>
                <input
                  id="app-form-location"
                  name="location"
                  type="text"
                  className="form-control"
                  placeholder="e.g. Orlando, FL or Remote"
                  value={location}
                  onChange={(e) => setLocation(e.target.value)}
                />
              </div>

              <div className="col-md-6">
                <label
                  htmlFor="app-form-status"
                  className="form-label small fw-semibold"
                >
                  Status <span className="text-danger">*</span>
                </label>
                <select
                  id="app-form-status"
                  name="status"
                  className="form-select"
                  value={status}
                  onChange={(e) => setStatus(e.target.value)}
                >
                  {APPLICATION_STATUSES.map((s) => (
                    <option key={s} value={s}>
                      {s}
                    </option>
                  ))}
                </select>
              </div>

              <div className="col-md-6">
                <label
                  htmlFor="app-form-salary"
                  className="form-label small fw-semibold"
                >
                  Hourly Pay ($)
                </label>
                <input
                  id="app-form-salary"
                  name="salaryHourly"
                  type="number"
                  min="0"
                  step="any"
                  className="form-control"
                  placeholder="e.g. 45"
                  value={salaryHourly}
                  onChange={(e) => setSalaryHourly(e.target.value)}
                />
              </div>

              <div className="col-md-6">
                <label
                  htmlFor="app-form-date"
                  className="form-label small fw-semibold"
                >
                  Date Applied
                </label>
                <input
                  id="app-form-date"
                  name="dateApplied"
                  type="date"
                  className="form-control"
                  value={dateApplied}
                  onChange={(e) => setDateApplied(e.target.value)}
                />
              </div>
            </div>
          </div>

          <div className="card-footer bg-surface border-top d-flex justify-content-end gap-2 py-3 px-4 rounded-bottom-4">
            <button
              type="button"
              className="btn btn-outline-secondary btn-sm"
              onClick={onClose}
              disabled={isSaving}
            >
              Cancel
            </button>
            <button
              type="submit"
              className="btn btn-primary btn-sm fw-semibold"
              disabled={isSaving}
            >
              {isSaving ? (
                <>
                  <span
                    className="spinner-border spinner-border-sm me-1"
                    role="status"
                    aria-hidden="true"
                  ></span>
                  Saving...
                </>
              ) : isEditing ? (
                'Save Changes'
              ) : (
                'Add Application'
              )}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}

export default ApplicationFormModal;
