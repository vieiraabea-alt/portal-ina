/* Portal INA · entrada (recebe o formulário de /login.html) */
const COOKIE = 'ina_sessao';
const DIAS = 30;

const hex = buf => [...new Uint8Array(buf)].map(b => b.toString(16).padStart(2, '0')).join('');
const sha256 = async t => hex(await crypto.subtle.digest('SHA-256', new TextEncoder().encode(t)));
async function assinatura(segredo, texto) {
  const key = await crypto.subtle.importKey('raw', new TextEncoder().encode(segredo), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  return hex(await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(texto)));
}
function destinoSeguro(v) {
  return typeof v === 'string' && v.startsWith('/') && !v.startsWith('//') && !v.startsWith('/\\') ? v : '/';
}
function iguais(a, b) {
  if (a.length !== b.length) return false;
  let d = 0; for (let i = 0; i < a.length; i++) d |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return d === 0;
}

export async function POST(request) {
  const origem = new URL(request.url).origin;
  let dados;
  try { dados = await request.formData(); } catch (e) { dados = new FormData(); }
  const usuario = String(dados.get('usuario') || '').trim().toLowerCase();
  const senha = String(dados.get('senha') || '');
  const volta = destinoSeguro(String(dados.get('volta') || '/'));

  const U = (process.env.PORTAL_USUARIO || '').trim().toLowerCase();
  const H = (process.env.PORTAL_SENHA_SHA256 || '').trim().toLowerCase();
  const S = process.env.PORTAL_SEGREDO || '';

  const certo = U && H && S && iguais(usuario, U) && iguais(await sha256(senha), H);
  if (!certo) {
    await new Promise(r => setTimeout(r, 800)); // freia tentativas em sequência
    const erro = new URL('/login.html', origem);
    erro.searchParams.set('erro', '1');
    if (volta !== '/') erro.searchParams.set('volta', volta);
    return new Response(null, { status: 303, headers: { Location: erro.toString() } });
  }
  const exp = Date.now() + DIAS * 24 * 60 * 60 * 1000;
  const token = exp + '.' + await assinatura(S, 'ina:' + exp);
  return new Response(null, {
    status: 303,
    headers: {
      Location: new URL(volta, origem).toString(),
      'Set-Cookie': `${COOKIE}=${encodeURIComponent(token)}; Path=/; Max-Age=${DIAS * 86400}; HttpOnly; Secure; SameSite=Lax`
    }
  });
}

export function GET(request) {
  return new Response(null, { status: 303, headers: { Location: new URL('/login.html', new URL(request.url).origin).toString() } });
}
