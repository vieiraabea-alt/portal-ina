/* Portal INA · bloqueio por login
   Toda página e arquivo do portal exige o cookie de sessão criado em /api/login.
   Ficam livres só a tela de login, as rotas de login/saída e o logo usado na tela de login.
   Usuário, senha (só o hash) e o segredo da sessão ficam nas variáveis de ambiente da Vercel:
   PORTAL_USUARIO, PORTAL_SENHA_SHA256 e PORTAL_SEGREDO. */
export const config = {
  matcher: ['/((?!login\\.html|api/|assets/logo-escuro\\.png|assets/icone\\.png|favicon\\.ico).*)']
};

const COOKIE = 'ina_sessao';

async function assinatura(segredo, texto) {
  const key = await crypto.subtle.importKey('raw', new TextEncoder().encode(segredo), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  const sig = await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(texto));
  return [...new Uint8Array(sig)].map(b => b.toString(16).padStart(2, '0')).join('');
}

export async function sessaoValida(cookieHeader, segredo) {
  if (!segredo || !cookieHeader) return false;
  const m = cookieHeader.match(new RegExp('(?:^|;\\s*)' + COOKIE + '=([^;]+)'));
  if (!m) return false;
  const [exp, sig] = decodeURIComponent(m[1]).split('.');
  if (!exp || !sig || Number(exp) < Date.now()) return false;
  return sig === await assinatura(segredo, 'ina:' + exp);
}

export default async function middleware(request) {
  const ok = await sessaoValida(request.headers.get('cookie'), process.env.PORTAL_SEGREDO);
  if (ok) return new Response(null, { headers: { 'x-middleware-next': '1' } });
  const url = new URL(request.url);
  const volta = url.pathname + url.search;
  const login = new URL('/login.html', url.origin);
  if (volta && volta !== '/' && volta !== '/index.html') login.searchParams.set('volta', volta);
  return Response.redirect(login.toString(), 302);
}
