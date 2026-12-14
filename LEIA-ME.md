# Portal Social Media · INA

Mesmo portal da Naves Aero, com a identidade da INA (Livro de Marca, dez/2026) e banco próprio.
Cobre INA institucional, Lympa PRO Profissional e Lympa PRO Casa.

## Quem é quem

| Pessoa | Papel | O que pode fazer | Link pessoal |
|---|---|---|---|
| Ivaldo | Aprovador | Único que marca "Aprovado" (botão ou comentário "aprovado") | `/?aprovador=edcc013bed` |
| David | Revisor | Comenta e aprova pautas (vão para o design) | `/?revisor=1d14f9e866` |
| Andrés | Revisor | Comenta e aprova pautas (vão para o design) | `/?revisor=44202dc5de` |
| Beatriz | Revisora final | Aprova pautas e é a única que libera o criativo para o Ivaldo | `/?revisor=66a50259b0` |
| André | Designer | Sobe as artes no campo "Arte do post" | `/?design=3016c02581` |

Cada link vai depois do endereço do portal (ex.: `https://ina-portal.vercel.app/?revisor=66a50259b0`).
O último link aberto no navegador define quem está comentando (botão "Não é você?" para trocar).
Os códigos de aprovador e revisor ficam só no banco; o do designer fica em `config.js`.

## Esteira

Conteúdo (pauta) → David, Andrés ou Beatriz comentam "aprovado" → Designer (@André no Chat)
→ André sobe a arte → Aprovação Marketing (@David @Andrés @Beatriz)
→ Beatriz comenta "aprovado" → Aprovação Ivaldo (@Ivaldo no grupo dele)
→ Ivaldo aprova → Agendar (@Beatriz) → Concluído.
Ajuste pedido ou "Não aprovado" avisa o André.

## Arquivos

| Arquivo | Para que serve |
|---|---|
| `index.html` | O portal. Não precisa mexer. |
| `config.js` | Nome, chaves do Supabase, código do designer e links de docs. |
| `conteudo.js` | Os posts do mês. Único arquivo que muda todo mês. |
| `reciclagem.js` | Banco de reciclagem do perfil (vazio por enquanto). |
| `login.html`, `middleware.js`, `api/` | Login único da equipe. |
| `assets/` | Logos e ícone da INA. |
| `supabase-ina.sql` | Instala o banco inteiro num projeto Supabase novo. |

## Colocar no ar

1. **Supabase**: crie um projeto novo (ex.: `portal-ina`) → SQL Editor → cole `supabase-ina.sql` → Run.
   Depois, em Project Settings → API, copie a Project URL e a chave publishable/anon para `config.js`.
2. **GitHub**: suba esta pasta num repositório novo (ex.: `portal-ina`).
3. **Vercel**: Add New → Project → importe o repositório → Deploy (site estático, sem build).
4. **Login** (Vercel → Settings → Environment Variables), igual ao da Naves:
   - `PORTAL_USUARIO`: o usuário da equipe
   - `PORTAL_SENHA_SHA256`: o hash SHA-256 da senha (em minúsculas)
   - `PORTAL_SEGREDO`: um texto longo e aleatório
   Depois, Redeploy.
5. **Chat** (opcional, pode ser depois): no Supabase, troque em `portal_privado` os valores
   `gchat_webhook` (grupo do time), `gchat_webhook_aprovador` (grupo com o Ivaldo),
   `portal_link`/`portal_link_equipe` (endereço do portal) e os `mencao:...` (números do Google Chat).

## Conteúdo do mês e o Google Drive

- A pasta do Drive com as artes precisa estar como "Qualquer pessoa com o link pode ver".
- O André cola o link do arquivo no próprio portal (link de designer), ou o ID entra em `arquivos: [...]` no `conteudo.js`.
- As pautas de janeiro/2027 em `conteudo.js` são de EXEMPLO; troque pelas reais.
