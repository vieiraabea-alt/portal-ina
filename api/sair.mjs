/* Portal INA · sair (apaga o cookie de sessão) */
export function GET(request) {
  return new Response(null, {
    status: 303,
    headers: {
      Location: new URL('/login.html', new URL(request.url).origin).toString(),
      'Set-Cookie': 'ina_sessao=; Path=/; Max-Age=0; HttpOnly; Secure; SameSite=Lax'
    }
  });
}
