import { config, fields, collection } from '@keystatic/core';

export default config({
  storage: { kind: 'github', repo: 'owner/name', branchPrefix: 'edit/' },
  collections: {
    news: collection({
      label: 'News',
      slugField: 'title',
      path: 'src/content/news/*',
      format: { contentField: 'content' },
      schema: {
        title: fields.slug({ name: { label: 'Title' } }),
        content: fields.markdoc({ label: 'Content' }),
      },
    }),
  },
});
