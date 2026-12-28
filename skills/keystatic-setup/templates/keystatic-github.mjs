// Keystatic's GitHub mode on a kit site: wraps the Astro config. The settings go together:
// without `server` the Worker's code is published, without 'node' the live build has no analytics.
import { existsSync, rmSync } from 'node:fs';
import cloudflare from '@astrojs/cloudflare';

let built;
const guard = {
  name: 'keystatic-github',
  hooks: {
    // Astro empties dist/ before a build but not these two: the old Worker, and Wrangler's pointer to it.
    'astro:config:setup': ({ command, config }) => {
      if (command !== 'build') return;
      for (const dir of ['server', 'deploy']) rmSync(new URL(`.wrangler/${dir}`, config.root), { recursive: true, force: true });
    },
    'astro:config:done': ({ config }) => { built = config; },
    'astro:build:done': () => {
      const { root, outDir, build: { server } } = built;
      // Published: the build's output folder, and dist/, which wrangler.jsonc uploads.
      const inside = [outDir, new URL('dist/', root)].some((dir) => server.href.startsWith(dir.href));
      if (!inside && !existsSync(new URL('server/entry.mjs', outDir))) return;
      rmSync(outDir, { recursive: true, force: true });
      if (inside) rmSync(server, { recursive: true, force: true });
      throw new Error("The Worker's code landed in the public folder. The build's output was removed. See scripts/keystatic-github.mjs.");
    },
  },
};

export function githubMode(config) {
  if (process.argv[2] === 'dev') return config;   // `astro dev`: Keystatic's setup page needs plain Node
  return {
    ...config,
    adapter: cloudflare({ imageService: 'compile', prerenderEnvironment: 'node' }),
    session: false,
    // Relative to dist/: the site stays in dist/, the Worker's code goes outside it.
    build: { ...config.build, client: './', server: '../.wrangler/server/' },
    integrations: [...(config.integrations ?? []), guard],
  };
}
