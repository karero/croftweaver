// Another integration's middleware that also asks to run first, and answers before the page does.
import { defineMiddleware } from 'astro:middleware';

export const onRequest = defineMiddleware(({ url }, next) =>
  url.pathname === '/keystatic/cached' ? new Response('from its cache') : next());
