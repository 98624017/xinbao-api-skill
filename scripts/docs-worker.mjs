export default {
  async fetch(request, env) {
    if (new URL(request.url).pathname !== '/') return new Response(null, { status: 404 })
    if (request.method === 'PUT') {
      const encoder = new TextEncoder()
      const auth = encoder.encode(request.headers.get('Authorization') || '')
      const expected = encoder.encode('Bearer ' + env.PUBLISH_TOKEN)
      if (!env.PUBLISH_TOKEN || auth.length !== expected.length || !crypto.subtle.timingSafeEqual(auth, expected)) {
        return new Response(null, { status: 401 })
      }
      const commit = request.headers.get('X-Commit') || ''
      const html = await request.text()
      if (!/^[0-9a-f]{40}$/.test(commit) || !html.startsWith('<!doctype html>') || !html.trimEnd().endsWith('</html>')) {
        return new Response('Invalid document', { status: 400 })
      }
      await env.DOCS.put('index.html', html, { metadata: { commit } })
      return new Response(null, { status: 204 })
    }
    if (!['GET', 'HEAD'].includes(request.method)) return new Response(null, { status: 405 })
    const { value, metadata } = await env.DOCS.getWithMetadata('index.html')
    if (!value) return new Response('Not published yet', { status: 503 })
    const headers = {
      'Content-Type': 'text/html; charset=utf-8',
      'Content-Security-Policy': "default-src 'none'; style-src 'unsafe-inline'; frame-ancestors 'none'; base-uri 'none'; form-action 'none'",
      'Cache-Control': 'no-cache',
      'ETag': '"' + metadata.commit + '"'
    }
    const cached = request.headers.get('If-None-Match')?.replace(/^W\//, '')
    if (cached === headers.ETag) return new Response(null, { status: 304, headers })
    return new Response(request.method === 'HEAD' ? null : value, { headers })
  }
}
