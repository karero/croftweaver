// The real Keystatic admin in Chromium, GitHub's API answered here: what the branch list offers
// and where a save goes. Usage: NODE_PATH=<site>/node_modules node picker.cjs <baseURL>
const { createHash } = require('node:crypto');
const { createServer } = require('node:http');
const { chromium } = require('@playwright/test');
const base = process.argv[2];

const heads = { main: 'a', production: 'b', 'edit/spring': 'c', 'feature-x': 'd' };
const ref = (name, k) => ({ __typename: 'Ref', id: 'ref_' + name, name, target: { __typename: 'Commit', id: 'c_' + name, oid: k.repeat(40), tree: { __typename: 'Tree', id: 't_' + name, oid: '4b825dc642cb6eb9a060e54bf8d69288fbee4904' } } });
const repository = {
  __typename: 'Repository', id: 'R1', isPrivate: true, owner: { __typename: 'User', id: 'U1', login: 'owner' }, name: 'name', viewerPermission: 'WRITE',
  defaultBranchRef: { __typename: 'Ref', id: 'ref_main', name: 'main' },
  refs: { __typename: 'RefConnection', nodes: Object.entries(heads).map(([n, k]) => ref(n, k)), pageInfo: { __typename: 'PageInfo', hasNextPage: false, endCursor: null } },
  forks: { __typename: 'RepositoryConnection', nodes: [] },
};
// The tree after a commit: the files that commit added, so the admin can open the new entry.
const committed = '9'.repeat(40);
const sha1 = (b) => createHash('sha1').update(b).digest('hex');
const treeOf = (additions) => {
  const entries = new Map();
  for (const { path, contents } of additions) {
    const bytes = Buffer.from(contents, 'base64');
    const parts = path.split('/');
    for (let i = 1; i < parts.length; i++) {
      const dir = parts.slice(0, i).join('/');
      entries.set(dir, { path: dir, mode: '040000', type: 'tree', sha: sha1(dir) });
    }
    entries.set(path, { path, mode: '100644', type: 'blob', sha: sha1(Buffer.concat([Buffer.from(`blob ${bytes.length}\0`), bytes])), size: bytes.length });
  }
  return [...entries.values()];
};
const viewer = { __typename: 'User', id: 'U2', name: 'Editor', login: 'editor', avatarUrl: '', databaseId: 1 };
const cors = { 'access-control-allow-origin': '*', 'access-control-allow-headers': '*', 'access-control-allow-methods': '*' };

// A commit refused by a GitHub rule, in the words GitHub used for a refused delete on 2026-12-28.
// Only the words were recorded; the error's `type` here is assumed.
const refusal = { data: { createCommitOnBranch: null }, errors: [{ type: 'UNPROCESSABLE', path: ['createCommitOnBranch'], message: 'Repository rule violations found\n\nCannot update this protected ref.\n\n' }] };

// refuse: the branch whose commits the stand-in refuses; refuseDelete: refuse any delete.
async function session(browser, refuse, refuseDelete) {
  const ctx = await browser.newContext({ baseURL: base });
  const writes = [];
  let added = [];
  await ctx.addCookies([{ name: 'keystatic-gh-access-token', value: 'fake', url: base }]);
  await ctx.route((u) => u.origin !== new URL(base).origin, async (route) => {
    const r = route.request();
    const u = new URL(r.url());
    const json = (b) => route.fulfill({ status: 200, headers: cors, contentType: 'application/json', body: JSON.stringify(b) });
    if (u.hostname !== 'api.github.com') return route.abort();
    if (r.method() === 'OPTIONS') return route.fulfill({ status: 204, headers: cors });
    if (u.pathname.includes('/git/trees/')) return json({ sha: 'x', tree: u.pathname.endsWith(committed) ? treeOf(added) : [], truncated: false });
    const { query, variables } = r.postDataJSON();
    if (/query GitHubAppShell/.test(query)) return json({ data: { repository, viewer } });
    if (/mutation CreateBranch/.test(query)) {
      const name = variables.input.name.replace('refs/heads/', '');
      writes.push(`new branch ${name} from ${variables.input.oid[0]}`);
      return json({ data: { createRef: { __typename: 'CreateRefPayload', ref: ref(name, 'e') } } });
    }
    if (/mutation CreateCommit/.test(query)) {
      const branch = variables.input.branch.branchName;
      const deletes = (variables.input.fileChanges.deletions || []).length > 0;
      writes.push(`${deletes ? 'delete on' : 'commit to'} ${branch}`);
      if (branch === refuse || (deletes && refuseDelete)) return json(refusal);
      added = variables.input.fileChanges.additions || [];
      const next = ref(branch, 'f');
      next.target.tree.oid = committed;
      return json({ data: { createCommitOnBranch: { __typename: 'CreateCommitOnBranchPayload', ref: { ...next, name: undefined } } } });
    }
    return json({ data: { repository: { __typename: 'Repository', id: 'R1', pullRequests: null, ref: null } } });
  });
  return { page: await ctx.newPage(), writes };
}

async function branchList(page, at) {
  await page.goto('/keystatic/branch/' + at);
  const box = page.getByRole('combobox', { name: /current branch/i });
  await box.waitFor({ timeout: 30000 });
  await box.click();
  await page.getByRole('option', { name: 'edit/spring' }).waitFor();
  return (await page.getByRole('option').allInnerTexts()).map((s) => s.replace(/\s+/g, ' ').trim());
}

async function until(test) {
  for (let i = 0; i < 150 && !test(); i++) await new Promise((r) => setTimeout(r, 100));
}

let failed = 0;
function is(what, got, want) {
  if (JSON.stringify(got) === JSON.stringify(want)) return console.log(`ok   picker: ${what}`);
  console.log(`FAIL picker: ${what}\n     got:  ${JSON.stringify(got)}\n     want: ${JSON.stringify(want)}`);
  failed = 1;
}

(async () => {
  const browser = await chromium.launch();
  try {
    let s = await session(browser);
    await s.page.goto('/keystatic');
    await s.page.waitForURL(/\/branch\//, { timeout: 30000 });
    is('the admin opens on the default branch', new URL(s.page.url()).pathname, '/keystatic/branch/main');
    is('the list on main', await branchList(s.page, 'main'), ['main Default branch', 'edit/spring']);
    // Known behaviour, pinned so that a change is noticed: the prefix does not close the address.
    is('production is listed when opened by its address', await branchList(s.page, 'production'), ['main Default branch', 'production', 'edit/spring']);

    // A save on the production address is known behaviour too: the skill warns about it.
    for (const [at, refuse] of [['main'], ['production'], ['main', 'main']]) {
      s = await session(browser, refuse);
      await s.page.goto(`/keystatic/branch/${at}/collection/news/create`);
      await s.page.getByLabel('Title').first().fill('Hello');
      await s.page.getByRole('button', { name: /^create$/i }).first().click();
      await until(() => s.writes.length >= 1);
      if (!refuse) {
        await s.page.waitForURL(/\/item\/hello$/, { timeout: 30000 });
        is(`a save on ${at} commits to ${at}`, s.writes, [`commit to ${at}`]);
        continue;
      }
      const dialog = s.page.getByRole('dialog');
      await dialog.getByRole('textbox').fill('fix-hello');
      await dialog.getByRole('button', { name: /create/i }).last().click();
      await until(() => s.writes.length >= 3);
      is('a refused save goes to a new edit/ branch', s.writes, ['commit to main', 'new branch edit/fix-hello from a', 'commit to edit/fix-hello']);
    }

    // A refused delete has no such offer: GitHub's words appear and the entry stays.
    s = await session(browser, undefined, true);
    await s.page.goto('/keystatic/branch/production/collection/news/create');
    await s.page.getByLabel('Title').first().fill('Hello');
    await s.page.getByRole('button', { name: /^create$/i }).first().click();
    await s.page.waitForURL(/\/item\/hello$/, { timeout: 30000 });
    await s.page.getByRole('button', { name: /delete entry/i }).click();
    await s.page.getByRole('button', { name: /yes, delete/i }).click();
    await s.page.getByText('Cannot update this protected ref.').waitFor({ timeout: 30000 });
    is('a refused delete makes no new branch', s.writes, ['commit to production', 'delete on production']);
    is('it shows the error, offers no branch and keeps the entry', [
      await s.page.getByText('Repository rule violations found').count() > 0,
      await s.page.getByRole('dialog').count(),
      new URL(s.page.url()).pathname,
      await s.page.getByLabel('Title').first().inputValue(),
    ], [true, 0, '/keystatic/branch/production/collection/news/item/hello', 'Hello']);

    // No other page may show the admin in a frame: not another site's, not one of the same site,
    // where the frame would be signed in.
    const other = createServer((_, r) => r.setHeader('content-type', 'text/html').end(`<iframe src="${base}/keystatic"></iframe>`)).listen(0);
    const { port } = other.address();
    for (const [who, host] of [['another site', 'localhost'], ['the same site', '127.0.0.1']]) {
      s = await session(browser);
      await s.page.route((u) => u.port === String(port), (r) => r.continue());
      await s.page.goto(`http://${host}:${port}/`);
      is(`${who} cannot frame the admin`, s.page.frames()[1].url(), 'chrome-error://chromewebdata/');
    }
    other.close();
  } catch (e) {
    console.log('FAIL picker: ' + e.message.slice(0, 1500));
    failed = 1;
  } finally {
    await browser.close();
  }
  process.exit(failed);
})();
