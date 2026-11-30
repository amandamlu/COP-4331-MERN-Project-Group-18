import { useMemo, useState } from 'react';
import {
  formatApplicationDate,
  getStatusBadgeClass,
} from '../utils/emailImportHelpers';

export interface ApplicationData {
  id: string;
  company: string;
  role: string;
  location: string;
  status: string;
  salaryHourly: string;
  dateApplied: string;
}

type SortKey =
  | 'company'
  | 'role'
  | 'location'
  | 'status'
  | 'salaryHourly'
  | 'dateApplied';

type SortDir = 'asc' | 'desc';

interface ApplicationListProps {
  applications: ApplicationData[];
  hasActiveFilters?: boolean;
  onClearFilters?: () => void;
  onEdit?: (app: ApplicationData) => void;
  onDelete: (app: ApplicationData) => void;
}

const COLUMNS: { key: SortKey; label: string }[] = [
  { key: 'company', label: 'Company' },
  { key: 'role', label: 'Role' },
  { key: 'location', label: 'Location' },
  { key: 'status', label: 'Status' },
  { key: 'salaryHourly', label: 'Hourly ($)' },
  { key: 'dateApplied', label: 'Date Applied' },
];

function ApplicationList({
  applications,
  hasActiveFilters = false,
  onClearFilters,
  onEdit,
  onDelete,
}: ApplicationListProps) {
  const [sortKey, setSortKey] = useState<SortKey | null>(null);
  const [sortDir, setSortDir] = useState<SortDir>('asc');

  function handleSort(key: SortKey) {
    if (sortKey === key) {
      setSortDir((prev) => (prev === 'asc' ? 'desc' : 'asc'));
      return;
    }
    setSortKey(key);
    setSortDir(key === 'dateApplied' || key === 'salaryHourly' ? 'desc' : 'asc');
  }

  const sortedApplications = useMemo(() => {
    if (!sortKey) return applications;

    const factor = sortDir === 'asc' ? 1 : -1;
    return [...applications].sort((a, b) => {
      const rawA = a[sortKey].trim();
      const rawB = b[sortKey].trim();

      if (!rawA && !rawB) return 0;
      if (!rawA) return 1;
      if (!rawB) return -1;

      if (sortKey === 'salaryHourly') {
        const numA = Number(rawA);
        const numB = Number(rawB);
        if (!Number.isNaN(numA) && !Number.isNaN(numB)) {
          return (numA - numB) * factor;
        }
      }

      if (sortKey === 'dateApplied') {
        return rawA.localeCompare(rawB) * factor;
      }

      return (
        rawA.localeCompare(rawB, undefined, { sensitivity: 'base' }) * factor
      );
    });
  }, [applications, sortKey, sortDir]);

  return (
    <div className="table-responsive">
      <table className="table table-hover align-middle mb-0">
        <thead>
          <tr className="text-secondary small text-uppercase">
            {COLUMNS.map(({ key, label }) => {
              const isActive = sortKey === key;
              const ariaSort = isActive
                ? sortDir === 'asc'
                  ? 'ascending'
                  : 'descending'
                : 'none';
              return (
                <th key={key} scope="col" aria-sort={ariaSort}>
                  <button
                    type="button"
                    className="sortable-th-btn"
                    onClick={() => handleSort(key)}
                  >
                    <span>{label}</span>
                    <i
                      className={`bi ${
                        isActive
                          ? sortDir === 'asc'
                            ? 'bi-arrow-up text-primary'
                            : 'bi-arrow-down text-primary'
                          : 'bi-arrow-down-up text-muted opacity-50'
                      }`}
                      aria-hidden="true"
                    ></i>
                  </button>
                </th>
              );
            })}
            <th scope="col">Action</th>
          </tr>
        </thead>
        <tbody>
          {sortedApplications.length === 0 ? (
            <tr>
              <td colSpan={7} className="text-center text-secondary py-4">
                {hasActiveFilters ? (
                  <>
                    <span>
                      No applications match your current search or status filter.
                    </span>
                    {onClearFilters && (
                      <button
                        type="button"
                        className="btn btn-link btn-sm p-0 ms-2 text-decoration-none fw-semibold"
                        onClick={onClearFilters}
                      >
                        Clear filters
                      </button>
                    )}
                  </>
                ) : (
                  'No applications yet. Click "+ Add Application" to track your first internship.'
                )}
              </td>
            </tr>
          ) : (
            sortedApplications.map((app) => (
              <tr key={app.id} className="app-row">
                <td className="fw-semibold text-dark">{app.company}</td>
                <td>{app.role}</td>
                <td>{app.location || '—'}</td>
                <td>
                  <span className={`badge ${getStatusBadgeClass(app.status)}`}>
                    {app.status}
                  </span>
                </td>
                <td className="tabular-nums">
                  {app.salaryHourly ? `$${app.salaryHourly}` : '—'}
                </td>
                <td className="tabular-nums text-nowrap">
                  {formatApplicationDate(app.dateApplied)}
                </td>
                <td>
                  <div className="d-flex gap-1 app-row-actions">
                    {onEdit && (
                      <button
                        type="button"
                        className="btn-ghost-action btn-ghost-edit"
                        onClick={() => onEdit(app)}
                        aria-label={`Edit ${app.company}`}
                        title="Edit"
                      >
                        <i className="bi bi-pencil"></i>
                      </button>
                    )}

                    <button
                      type="button"
                      className="btn-ghost-action btn-ghost-delete"
                      onClick={() => onDelete(app)}
                      aria-label={`Delete ${app.company}`}
                      title="Delete"
                    >
                      <i className="bi bi-trash"></i>
                    </button>
                  </div>
                </td>
              </tr>
            ))
          )}
        </tbody>
      </table>
    </div>
  );
}

export default ApplicationList;
