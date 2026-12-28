// The starter's config wrapped as the keystatic-setup skill's GitHub mode says, step 2.
import { defineConfig } from 'astro/config';
import sitemap from '@astrojs/sitemap';
import react from '@astrojs/react';
import markdoc from '@astrojs/markdoc';
import keystatic from '@keystatic/astro';
import { githubMode } from './scripts/keystatic-github.mjs';

export default githubMode(defineConfig({
  site: 'https://example.com',
  compressHTML: true,
  trailingSlash: 'never',
  build: { format: 'file', inlineStylesheets: 'always' },
  vite: { preview: { strictPort: true } },
  integrations: [sitemap({ changefreq: 'monthly', priority: 0.7 }), react(), markdoc(), keystatic()],
}));
