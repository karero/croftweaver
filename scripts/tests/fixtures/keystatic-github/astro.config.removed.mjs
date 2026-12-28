// The same site after the skill's "Removing GitHub mode": Keystatic in local mode, markdoc() kept.
import { defineConfig } from 'astro/config';
import sitemap from '@astrojs/sitemap';
import react from '@astrojs/react';
import markdoc from '@astrojs/markdoc';
import keystatic from '@keystatic/astro';

const isDev = process.argv.includes('dev');

export default defineConfig({
  site: 'https://example.com',
  compressHTML: true,
  trailingSlash: 'never',
  build: { format: 'file', inlineStylesheets: 'always' },
  vite: { preview: { strictPort: true } },
  integrations: [sitemap({ changefreq: 'monthly', priority: 0.7 }), react(), markdoc(), ...(isDev ? [keystatic()] : [])],
});
