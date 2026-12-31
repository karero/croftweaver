// A site's own middleware: a policy on every answer, one early answer, one redirect.
import { defineMiddleware } from 'astro:middleware';

export const onRequest = defineMiddleware(async ({ url }, next) => {
  if (url.pathname === '/keystatic/blocked') return new Response('no', { status: 401 });
  if (url.pathname === '/keystatic/moved') return Response.redirect('https://example.com/', 302);
  const answer = await next();
  answer.headers.set('Content-Security-Policy', "object-src 'none'");
  return answer;
});
