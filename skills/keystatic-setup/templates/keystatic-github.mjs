// Keystatic's GitHub mode on a kit site: wraps the Astro config. The settings go together:
// without `server` the Worker's code is published, without 'node' the live build has no analytics.
import { existsSync, rmSync } from 'node:fs';
import cloudflare from '@astrojs/cloudflare';

// public/_headers does not reach what the Worker answers, so Keystatic's answers get the frame rule
// here. The policy is appended: one that the site's own middleware set stays in force.
const FRAME_RULE = 'virtual:keystatic-github/frame-rule';
const plugin = {
  name: 'keystatic-github-frame-rule',
  resolveId: (id) => (id === FRAME_RULE ? `\0${id}` : undefined),
  load: (id) => (id === `\0${FRAME_RULE}` ? `
    export async function onRequest({ routePattern }, next) {
      const reply = await next();
      if (!routePattern.match(/^\\/(api\\/)?keystatic(\\/|$)/)) return reply;
      const answer = new Response(reply.body, reply); // a redirect's own headers cannot be changed
      answer.headers.set('X-Frame-Options', 'DENY');
      answer.headers.append('Content-Security-Policy', "frame-ancestors 'none'");
      return answer;
    }` : undefined),
};
const frameRule = {
  name: 'keystatic-github-frame-rule',
  hooks: {
    'astro:config:setup': ({ command, addMiddleware, updateConfig }) => {
      if (command !== 'build') return;
      updateConfig({ vite: { plugins: [plugin] } });
      addMiddleware({ order: 'pre', entrypoint: FRAME_RULE });
    },
    // An update that moves Keystatic's routes would drop the rule without a word: stop instead.
    'astro:routes:resolved': ({ routes }) => {
      const found = (route) => routes.some(({ pattern }) => pattern === route);
      if (found('/keystatic/[...params]') && found('/api/keystatic/[...params]')) return;
      throw new Error("Keystatic's routes are not where they were, so its pages would lose the rule against framing. Is keystatic() in the config's integrations? If an update moved them, do not take it until the toolkit has a newer scripts/keystatic-github.mjs.");
    },
  },
};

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
    integrations: [frameRule, ...(config.integrations ?? []), guard],   // first: its rule covers every other middleware
  };
}
