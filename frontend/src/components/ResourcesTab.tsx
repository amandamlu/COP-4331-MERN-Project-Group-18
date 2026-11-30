import { useMemo, useState } from 'react';
import ResourceCard from './ResourceCard';
import { useResources } from '../hooks/useResources';
import {
  RESOURCE_CATEGORIES,
  type ResourceCategory,
  type ResourceItem,
} from '../types/resource';

const CATEGORY_ICONS: Record<ResourceCategory, string> = {
  'Finding Internships': 'bi-briefcase',
  'Resumes and Applications': 'bi-file-earmark-text',
  'Interview Preparation': 'bi-code-slash',
  'Career Development': 'bi-graph-up-arrow',
};

function ResourcesTab() {
  const [selectedCategory, setSelectedCategory] = useState<
    ResourceCategory | 'All'
  >('All');
  const [searchQuery, setSearchQuery] = useState('');

  const { resources, isLoading, error, refreshResources } = useResources(
    selectedCategory,
    searchQuery,
  );

  const hasActiveFilters =
    selectedCategory !== 'All' || searchQuery.trim() !== '';

  const groupedResources = useMemo(() => {
    const groups = new Map<string, ResourceItem[]>();
    for (const cat of RESOURCE_CATEGORIES) {
      groups.set(cat, []);
    }

    for (const item of resources) {
      const existing = groups.get(item.Category);
      if (existing) {
        existing.push(item);
      } else {
        const other = groups.get('Other') || [];
        other.push(item);
        groups.set('Other', other);
      }
    }

    return Array.from(groups.entries()).filter(([, items]) => items.length > 0);
  }, [resources]);

  function handleClearFilters() {
    setSelectedCategory('All');
    setSearchQuery('');
  }

  return (
    <div>
      <div className="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pb-2 mb-3 border-bottom">
        <h1 className="h2 mb-0">Resources</h1>
        <button
          type="button"
          className="btn btn-outline-secondary btn-sm"
          onClick={refreshResources}
          disabled={isLoading}
        >
          <i className="bi bi-arrow-clockwise me-1"></i>
          Refresh
        </button>
      </div>

      {/* Category & Scoped Search Bar */}
      <div className="card shadow-sm border bg-surface p-3 mb-4">
        <div className="d-flex justify-content-between align-items-center flex-wrap gap-2">
          <div className="d-flex flex-wrap gap-2">
            <button
              type="button"
              className={`btn btn-sm rounded-pill ${
                selectedCategory === 'All' ? 'btn-primary' : 'btn-outline-secondary'
              }`}
              onClick={() => setSelectedCategory('All')}
            >
              <i className="bi bi-grid me-1"></i>
              All
            </button>

            {RESOURCE_CATEGORIES.map((category) => (
              <button
                key={category}
                type="button"
                className={`btn btn-sm rounded-pill ${
                  selectedCategory === category
                    ? 'btn-primary'
                    : 'btn-outline-secondary'
                }`}
                onClick={() => setSelectedCategory(category)}
              >
                <i className={`bi ${CATEGORY_ICONS[category]} me-1`}></i>
                {category}
              </button>
            ))}
          </div>

          <div className="toolbar-search">
            <i
              className="bi bi-search toolbar-search-icon"
              aria-hidden="true"
            ></i>
            <input
              id="resources-search"
              name="resourcesSearch"
              type="text"
              className="form-control form-control-sm"
              placeholder="Search resources..."
              aria-label="Search resources"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
            />
            {searchQuery && (
              <button
                type="button"
                className="toolbar-search-clear"
                aria-label="Clear resource search"
                onClick={() => setSearchQuery('')}
              >
                <i className="bi bi-x-lg" aria-hidden="true"></i>
              </button>
            )}
          </div>
        </div>

        {(!isLoading || hasActiveFilters) && (
          <div className="d-flex justify-content-between align-items-center flex-wrap gap-2 mt-2 pt-2 border-top small text-secondary">
            <span>
              {isLoading
                ? 'Updating results...'
                : `Showing ${resources.length} ${
                    resources.length === 1 ? 'resource' : 'resources'
                  }`}
            </span>
            {hasActiveFilters && (
              <button
                type="button"
                className="btn btn-link btn-sm p-0 text-decoration-none"
                onClick={handleClearFilters}
              >
                Clear filters
              </button>
            )}
          </div>
        )}
      </div>

      {/* Main Content States */}
      {isLoading ? (
        <div className="text-center text-secondary py-5">
          <div
            className="spinner-border spinner-border-sm text-primary me-2"
            role="status"
          >
            <span className="visually-hidden">Loading resources...</span>
          </div>
          Loading resources...
        </div>
      ) : error ? (
        <div
          className="alert alert-warning d-flex justify-content-between align-items-center flex-wrap gap-2"
          role="alert"
        >
          <span>{error}</span>
          <button
            type="button"
            className="btn btn-sm btn-outline-secondary"
            onClick={refreshResources}
          >
            Retry
          </button>
        </div>
      ) : resources.length === 0 ? (
        <div className="card shadow-sm border-0 rounded-4 p-5 text-center bg-surface">
          <div className="mb-3 text-secondary">
            <i className="bi bi-book display-4"></i>
          </div>
          {hasActiveFilters ? (
            <>
              <h2 className="h5 fw-bold">No Matching Resources</h2>
              <p className="text-secondary mb-3">
                No resources match your current category or search filter.
              </p>
              <div>
                <button
                  type="button"
                  className="btn btn-primary btn-sm"
                  onClick={handleClearFilters}
                >
                  Clear Filters
                </button>
              </div>
            </>
          ) : (
            <>
              <h2 className="h5 fw-bold">No Resources Available</h2>
              <p className="text-secondary mb-3">
                No internship resources have been added yet.
              </p>
              <div>
                <button
                  type="button"
                  className="btn btn-primary btn-sm"
                  onClick={refreshResources}
                >
                  <i className="bi bi-arrow-clockwise me-1"></i>
                  Refresh
                </button>
              </div>
            </>
          )}
        </div>
      ) : selectedCategory === 'All' && !searchQuery.trim() ? (
        <div className="d-flex flex-column gap-4">
          {groupedResources.map(([category, items]) => {
            const iconClass =
              CATEGORY_ICONS[category as ResourceCategory] ?? 'bi-bookmark';
            return (
              <section key={category}>
                <div className="d-flex align-items-center gap-2 mb-3">
                  <i className={`bi ${iconClass} text-primary`}></i>
                  <h2 className="h5 fw-bold mb-0">{category}</h2>
                  <span className="badge rounded-pill bg-secondary-subtle text-secondary-emphasis">
                    {items.length}
                  </span>
                </div>
                <div className="row row-cols-1 row-cols-md-2 row-cols-xl-3 g-3">
                  {items.map((resource) => (
                    <ResourceCard
                      key={resource._id}
                      resource={resource}
                      showCategoryBadge={false}
                    />
                  ))}
                </div>
              </section>
            );
          })}
        </div>
      ) : (
        <div className="row row-cols-1 row-cols-md-2 row-cols-xl-3 g-3">
          {resources.map((resource) => (
            <ResourceCard
              key={resource._id}
              resource={resource}
              showCategoryBadge={true}
            />
          ))}
        </div>
      )}
    </div>
  );
}

export default ResourcesTab;
