/* =========================================================
   CONFIGURAÇÃO DO PORTAL — INA
   Edite só os valores entre aspas.
   ========================================================= */
window.PORTAL_CONFIG = {
  cliente: 'INA',
  subtitulo: 'Portal Social Media',

  // Identificador do cliente no banco. Não mude depois de publicar
  // (se mudar, os status e comentários antigos deixam de aparecer).
  slug: 'ina',

  // Nome da agência, mostrado no rodapé do menu. Deixe '' para esconder.
  agencia: '',

  // Supabase do Portal INA (projeto separado do da Naves).
  // Sem isso, o portal funciona em "modo demonstração".
  supabaseUrl: '',   // ex.: 'https://abcdefgh.supabase.co'
  supabaseKey: '',   // a chave "publishable" / "anon" do projeto

  // Código do link do designer (André): endereço-do-portal/?design=CÓDIGO
  // Esse link mostra o campo "Arte do post". Troque o código se o link vazar.
  codigoDesigner: '3016c02581',

  // Link do documento de roteiros e captação de Reels e Stories (botão no calendário). Opcional.
  linkRoteiros: '',

  // Link da pré-pauta no Google Docs (botão "Abrir pré-pauta"). Opcional.
  linkPrePauta: ''
};
