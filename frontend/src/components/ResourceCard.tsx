import type { ResourceItem } from '../types/resource';

interface ResourceCardProps {
  resource: ResourceItem;
  showCategoryBadge?: boolean;
}

function getSafeHref(rawUrl: string): string | null {
  try {
    const parsed = new URL(rawUrl);
    if (parsed.protocol === 'http:' || parsed.protocol === 'https:') {
      return parsed.href;
    }
    return null;
  } catch {
    return null;
  }
}

function getHostname(rawUrl: string): string {
  try {
    return new URL(rawUrl).hostname.replace(/^www\./, '');
  } catch {
    return rawUrl;
  }
}

function getCategoryBadgeClass(category: string): string {
  switch (category) {
    case 'Finding Internships':
      return 'bg-primary-subtle text-primary-emphasis border border-primary-subtle';
    case 'Resumes and Applications':
      return 'bg-success-subtle text-success-emphasis border border-success-subtle';
    case 'Interview Preparation':
      return 'bg-warning-subtle text-warning-emphasis border border-warning-subtle';
    case 'Career Development':
      return 'bg-info-subtle text-info-emphasis border border-info-subtle';
    default:
      return 'bg-secondary-subtle text-secondary-emphasis border border-secondary-subtle';
  }
}

function ResourceCard({
  resource,
  showCategoryBadge = true,
}: ResourceCardProps) {
  const safeHref = getSafeHref(resource.URL);
  const hostname = getHostname(resource.URL);

  return (
    <div className="col">
      <div className="card h-100 shadow-sm border-0 bg-white resource-card position-relative">
        <div className="card-body d-flex flex-column">
          <div className="d-flex justify-content-between align-items-start gap-2 mb-2">
            {showCategoryBadge ? (
              <span className={`badge ${getCategoryBadgeClass(resource.Category)}`}>
                {resource.Category}
              </span>
            ) : (
              <span></span>
            )}
            <i
              className="bi bi-box-arrow-up-right text-secondary small"
              aria-hidden="true"
            ></i>
          </div>

          <h3 className="h6 fw-bold mb-2 text-dark">{resource.Title}</h3>

          <p className="small text-secondary mb-3 flex-grow-1">
            {resource.Description}
          </p>

          <div className="d-flex justify-content-between align-items-center pt-2 border-top mt-auto">
            <span className="small text-muted text-truncate me-2">
              <i className="bi bi-globe2 me-1" aria-hidden="true"></i>
              {hostname}
            </span>
            {safeHref ? (
              <a
                href={safeHref}
                target="_blank"
                rel="noopener noreferrer"
                className="btn btn-link btn-sm text-decoration-none fw-semibold p-0 stretched-link flex-shrink-0"
              >
                Visit
                <i className="bi bi-arrow-up-right ms-1" aria-hidden="true"></i>
              </a>
            ) : (
              <span className="small text-muted flex-shrink-0">Invalid link</span>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}

export default ResourceCard;
