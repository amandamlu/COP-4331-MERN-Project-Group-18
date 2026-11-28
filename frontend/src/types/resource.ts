export const RESOURCE_CATEGORIES = [
  'Finding Internships',
  'Resumes and Applications',
  'Interview Preparation',
  'Career Development',
] as const;

export type ResourceCategory = (typeof RESOURCE_CATEGORIES)[number];

export interface ResourceItem {
  _id: string;
  Category: ResourceCategory | string;
  Title: string;
  Description: string;
  URL: string;
}

export interface ResourcesResponse {
  resources: ResourceItem[];
}
