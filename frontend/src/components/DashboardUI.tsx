import { useState, useEffect, useCallback } from 'react';
import { useNavigate } from 'react-router-dom';
import ApplicationFormModal from './ApplicationFormModal';
import ApplicationList, { type ApplicationData } from './ApplicationList';
import ConfirmDeleteModal from './ConfirmDeleteModal';
import EmailReviewTab from './EmailReviewTab';
import ResourcesTab from './ResourcesTab';
import ThemeToggle from './ThemeToggle';
import {
  useDashboardApplications,
  type SaveApplicationInput,
} from '../hooks/useDashboardApplications';
import { useEmailImports } from '../hooks/useEmailImports';
import { apiFetch, ApiError } from '../services/apiClient';
import {
  APPLICATION_STATUSES,
  type EmailImportApprovePayload,
} from '../types/emailImport';

type ActiveTab = 'dashboard' | 'email-review' | 'resources';

interface DashboardStats {
  totalApplications: number;
  interviewing: number;
  offers: number;
}

interface CurrentUserResponse {
  user?: {
    FirstName?: string;
    LastName?: string;
    Login?: string;
    Email?: string;
  };
}

function DashboardUI() {
  const navigate = useNavigate();
  const [activeTab, setActiveTab] = useState<ActiveTab>('dashboard');
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState('All');
  const [stats, setStats] = useState<DashboardStats | null>(null);
  const [statsVersion, setStatsVersion] = useState(0);
  const [currentUserLabel, setCurrentUserLabel] = useState<string | null>(null);

  // Modal state
  const [formModalState, setFormModalState] = useState<{
    isOpen: boolean;
    application: ApplicationData | null;
  }>({ isOpen: false, application: null });
  const [formError, setFormError] = useState<string | null>(null);
  const [isSaving, setIsSaving] = useState(false);

  const [deleteTarget, setDeleteTarget] = useState<ApplicationData | null>(null);
  const [deleteError, setDeleteError] = useState<string | null>(null);
  const [isDeleting, setIsDeleting] = useState(false);

  useEffect(() => {
    let cancelled = false;

    async function fetchCurrentUser() {
      try {
        const data = await apiFetch<CurrentUserResponse>('/api/auth/me');
        if (cancelled || !data?.user) return;
        const { FirstName, LastName, Login, Email } = data.user;
        const fullName = [FirstName, LastName].filter(Boolean).join(' ').trim();
        setCurrentUserLabel(fullName || Login || Email || null);
      } catch {
        // Non-fatal: header still renders cleanly without user name
      }
    }

    void fetchCurrentUser();

    return () => {
      cancelled = true;
    };
  }, []);

  useEffect(() => {
    let cancelled = false;

    async function fetchStats() {
      try {
        const data = await apiFetch<DashboardStats>(
          '/api/applications/stats',
        );

        if (!cancelled) {
          setStats(data);
        }
      } catch (err) {
        if (!cancelled) {
          console.error('Failed to load dashboard statistics:', err);
        }
      }
    }

    void fetchStats();

    return () => {
      cancelled = true;
    };
  }, [statsVersion]);

  const {
    applications,
    isLoading: isLoadingApps,
    error: appsError,
    refreshApplications,
    createApplication,
    updateApplication,
    deleteApplication,
    syncApprovedApplication,
  } = useDashboardApplications();

  const {
    forwardingAddress,
    isLoadingAddress,
    addressError,
    refreshForwardingAddress,
    imports,
    totalPending,
    isLoadingImports,
    importsError,
    matchedApplications,
    refreshImports,
    fetchImportDetails,
    editImport,
    approveImport,
    dismissImport,
  } = useEmailImports();

  function handleTabChange(tab: ActiveTab) {
    setActiveTab(tab);
    setSearch('');
    if (tab === 'email-review') {
      void refreshImports();
    }
  }

  function handleSignOut() {
    sessionStorage.removeItem('authToken');
    navigate('/login');
  }

  function handleOpenAddModal() {
    setFormError(null);
    setFormModalState({ isOpen: true, application: null });
  }

  function handleOpenEditModal(app: ApplicationData) {
    setFormError(null);
    setFormModalState({ isOpen: true, application: app });
  }

  function handleCloseFormModal() {
    setFormError(null);
    setFormModalState({ isOpen: false, application: null });
  }

  async function handleSaveApplication(
    payload: SaveApplicationInput,
    editingId: string | null,
  ) {
    setFormError(null);
    setIsSaving(true);

    try {
      if (editingId) {
        await updateApplication(editingId, payload);
      } else {
        await createApplication(payload);
      }
      setStatsVersion((prev) => prev + 1);
      handleCloseFormModal();
    } catch (err) {
      setFormError(
        err instanceof ApiError
          ? err.message
          : 'Failed to save application.',
      );
    } finally {
      setIsSaving(false);
    }
  }

  function handleRequestDelete(app: ApplicationData) {
    setDeleteError(null);
    setDeleteTarget(app);
  }

  async function handleConfirmDelete() {
    if (!deleteTarget) return;
    setDeleteError(null);
    setIsDeleting(true);

    try {
      await deleteApplication(deleteTarget.id);
      setStatsVersion((prev) => prev + 1);
      setDeleteTarget(null);
    } catch (err) {
      setDeleteError(
        err instanceof ApiError
          ? err.message
          : 'Failed to delete application.',
      );
    } finally {
      setIsDeleting(false);
    }
  }

  const handleApproveAndSync = useCallback(
    async (id: string, payload?: EmailImportApprovePayload) => {
      const result = await approveImport(id, payload);
      if (result.ok) {
        syncApprovedApplication(result.application);
        setStatsVersion((prev) => prev + 1);
      }
      return result;
    },
    [approveImport, syncApprovedApplication],
  );

  const filteredApplications = applications.filter((app) => {
    const query = search.trim().toLowerCase();
    const matchesSearch =
      !query ||
      app.company.toLowerCase().includes(query) ||
      app.role.toLowerCase().includes(query) ||
      app.location.toLowerCase().includes(query) ||
      app.status.toLowerCase().includes(query);
    const matchesStatus = statusFilter === 'All' || app.status === statusFilter;
    return matchesSearch && matchesStatus;
  });

  return (
    <div className="dashboard-wrapper">
      {/* Clean Top Header */}
      <header className="splint-header sticky-top d-flex align-items-center px-3 px-md-4">
        <a className="splint-brand" href="/dashboard">
          <img
            src="/favicon.png"
            alt="SPLINT"
            className="splint-brand-logo"
          />
          <span>SPLINT</span>
        </a>

        <div className="ms-auto d-flex align-items-center gap-3">
          {currentUserLabel && (
            <>
              <span className="text-secondary small d-flex align-items-center gap-1">
                <i className="bi bi-person text-muted" aria-hidden="true"></i>
                <span className="fw-medium text-body">{currentUserLabel}</span>
              </span>
              <span className="splint-user-divider" aria-hidden="true"></span>
            </>
          )}

          <div className="d-flex align-items-center gap-2">
            <ThemeToggle />
            <button
              type="button"
              className="btn btn-outline-secondary btn-sm d-inline-flex align-items-center gap-1"
              onClick={handleSignOut}
            >
              <i className="bi bi-box-arrow-right" aria-hidden="true"></i>
              <span>Sign out</span>
            </button>
          </div>
        </div>
      </header>

      {/* Sidebar + Main Content */}
      <div className="dashboard-body">
        {/* Left Sidebar */}
        <nav className="sidebar min-vh-100 pt-3 px-0">
          <div className="position-sticky">
            <ul className="nav flex-column">
              <li className="nav-item">
                <button
                  type="button"
                  className={`nav-link ${activeTab === 'dashboard' ? 'active' : ''}`}
                  onClick={() => handleTabChange('dashboard')}
                >
                  <i
                    className={`bi ${
                      activeTab === 'dashboard'
                        ? 'bi-house-door-fill'
                        : 'bi-house-door'
                    }`}
                  ></i>
                  Dashboard
                </button>
              </li>
              <li className="nav-item">
                <button
                  type="button"
                  className={`nav-link ${activeTab === 'email-review' ? 'active' : ''}`}
                  onClick={() => handleTabChange('email-review')}
                >
                  <i
                    className={`bi ${
                      activeTab === 'email-review'
                        ? 'bi-envelope-check-fill'
                        : 'bi-envelope-check'
                    }`}
                  ></i>
                  Email Review
                  {totalPending > 0 && (
                    <span className="badge rounded-pill bg-primary ms-auto">
                      {totalPending}
                    </span>
                  )}
                </button>
              </li>
              <li className="nav-item">
                <button
                  type="button"
                  className={`nav-link ${activeTab === 'resources' ? 'active' : ''}`}
                  onClick={() => handleTabChange('resources')}
                >
                  <i
                    className={`bi ${
                      activeTab === 'resources' ? 'bi-book-fill' : 'bi-book'
                    }`}
                  ></i>
                  Resources
                </button>
              </li>
            </ul>
          </div>
        </nav>

        {/* Main Content Area */}
        <main className="dashboard-main px-3 px-md-4 pt-3 pb-4">
            {activeTab === 'dashboard' ? (
              <>
                <div className="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pb-2 mb-3 border-bottom">
                  <h1 className="h2 mb-0">Dashboard</h1>
                  <div className="d-flex gap-2">
                    <button
                      type="button"
                      className="btn btn-outline-secondary btn-sm"
                      onClick={() => void refreshApplications()}
                      disabled={isLoadingApps}
                    >
                      <i className="bi bi-arrow-clockwise me-1"></i>
                      Refresh
                    </button>
                    <button
                      type="button"
                      className="btn btn-primary btn-sm"
                      onClick={handleOpenAddModal}
                    >
                      <i className="bi bi-plus-lg me-1"></i>
                      Add Application
                    </button>
                  </div>
                </div>

                {/* Unified Segmented KPI Strip */}
                <div className="kpi-strip shadow-sm mb-4">
                  <div className="row g-0">
                    {[
                      {
                        label: 'Total Applications',
                        value: stats?.totalApplications,
                        dotColor: '#64748b',
                      },
                      {
                        label: 'Interviewing',
                        value: stats?.interviewing,
                        dotColor: '#0d6efd',
                      },
                      {
                        label: 'Offers',
                        value: stats?.offers,
                        dotColor: '#198754',
                      },
                    ].map(({ label, value, dotColor }) => (
                      <div className="col-md-4 kpi-segment" key={label}>
                        <div className="d-flex align-items-center gap-2 mb-1">
                          <span
                            className="kpi-dot"
                            style={{ backgroundColor: dotColor }}
                            aria-hidden="true"
                          ></span>
                          <span className="kpi-label">{label}</span>
                        </div>
                        <div className="kpi-value">{value ?? '—'}</div>
                      </div>
                    ))}
                  </div>
                </div>

                {/* Applications Table Card */}
                <div className="card p-3 bg-surface shadow-sm border">
                  <div className="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
                    <div className="d-flex align-items-center gap-2">
                      <h2 id="applications" className="h5 fw-semibold mb-0">
                        Applications
                      </h2>
                      {!isLoadingApps && (
                        <span className="text-secondary small tabular-nums">
                          ({filteredApplications.length})
                        </span>
                      )}
                    </div>

                    <div className="d-flex align-items-center flex-wrap gap-2">
                      <div className="toolbar-search">
                        <i
                          className="bi bi-search toolbar-search-icon"
                          aria-hidden="true"
                        ></i>
                        <input
                          id="applications-search"
                          name="applicationsSearch"
                          type="text"
                          className="form-control form-control-sm"
                          placeholder="Search applications..."
                          aria-label="Search applications"
                          value={search}
                          onChange={(e) => setSearch(e.target.value)}
                        />
                        {search && (
                          <button
                            type="button"
                            className="toolbar-search-clear"
                            aria-label="Clear application search"
                            onClick={() => setSearch('')}
                          >
                            <i className="bi bi-x-lg" aria-hidden="true"></i>
                          </button>
                        )}
                      </div>

                      <select
                        id="applications-status-filter"
                        name="statusFilter"
                        className="form-select form-select-sm w-auto"
                        aria-label="Filter by status"
                        value={statusFilter}
                        onChange={(e) => setStatusFilter(e.target.value)}
                      >
                        <option value="All">All Statuses</option>
                        {APPLICATION_STATUSES.map((s) => (
                          <option key={s} value={s}>
                            {s}
                          </option>
                        ))}
                      </select>
                    </div>
                  </div>

                  {isLoadingApps ? (
                    <div className="text-center text-secondary py-4">
                      <div
                        className="spinner-border spinner-border-sm text-primary me-2"
                        role="status"
                      >
                        <span className="visually-hidden">
                          Loading applications...
                        </span>
                      </div>
                      Loading your applications...
                    </div>
                  ) : appsError ? (
                    <div className="alert alert-warning d-flex justify-content-between align-items-center mb-0">
                      <span>{appsError}</span>
                      <button
                        type="button"
                        className="btn btn-sm btn-outline-secondary"
                        onClick={() => void refreshApplications()}
                      >
                        Retry
                      </button>
                    </div>
                  ) : (
                    <ApplicationList
                      applications={filteredApplications}
                      hasActiveFilters={
                        search.trim() !== '' || statusFilter !== 'All'
                      }
                      onClearFilters={() => {
                        setSearch('');
                        setStatusFilter('All');
                      }}
                      onEdit={handleOpenEditModal}
                      onDelete={handleRequestDelete}
                    />
                  )}
                </div>
              </>
            ) : activeTab === 'email-review' ? (
              <EmailReviewTab
                applications={matchedApplications}
                forwardingAddress={forwardingAddress}
                isLoadingAddress={isLoadingAddress}
                addressError={addressError}
                onRetryAddress={() => void refreshForwardingAddress()}
                imports={imports}
                isLoadingImports={isLoadingImports}
                importsError={importsError}
                onRefreshImports={() => void refreshImports()}
                onFetchDetails={fetchImportDetails}
                onSaveEdit={editImport}
                onApprove={handleApproveAndSync}
                onDismiss={dismissImport}
              />
            ) : (
              <ResourcesTab />
            )}
        </main>
      </div>

      {/* Add / Edit Application Modal */}
      {formModalState.isOpen && (
        <ApplicationFormModal
          initialApplication={formModalState.application}
          isSaving={isSaving}
          error={formError}
          onClearError={() => setFormError(null)}
          onSave={handleSaveApplication}
          onClose={handleCloseFormModal}
        />
      )}

      {/* Delete Confirmation Modal */}
      {deleteTarget && (
        <ConfirmDeleteModal
          application={deleteTarget}
          isDeleting={isDeleting}
          error={deleteError}
          onConfirm={handleConfirmDelete}
          onCancel={() => {
            if (!isDeleting) {
              setDeleteError(null);
              setDeleteTarget(null);
            }
          }}
        />
      )}
    </div>
  );
}

export default DashboardUI;
