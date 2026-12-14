/* =========================================================
   CONTEÚDO DO MÊS — INA
   Um bloco { ... } por post. Campos:
     id           identificador único (não depende da data: pode mudar a data sem perder status e comentários)
     data         'AAAA-MM-DD'
     formato      'Estático' | 'Carrossel' | 'Reels' | 'Vídeo' | 'Story'
     editoria     marca e território (INA · Institucional, Lympa PRO Profissional · ..., Lympa PRO Casa · ...)
     redes        ['Instagram', 'LinkedIn', ...]
     tema, objetivo, direcionamento, copy, legenda, roteiro   (texto)
     statusPauta  (opcional) status inicial da pauta: 'aprovado', 'aguardando'...
     arquivos     IDs dos arquivos no Google Drive, na ordem dos slides.
                  O ID é o trecho entre /d/ e /view do link de compartilhamento.
                  A pasta precisa estar como "Qualquer pessoa com o link".
   Janeiro/2027: pautas de EXEMPLO a partir do Livro de Marca da INA (14/12/2026).
   Substitua pelas pautas reais do mês.
   ========================================================= */
window.PORTAL_POSTS = [
  {
    id: 'jan-institucional', data: '2027-01-05', formato: 'Reels', editoria: 'INA · Institucional', redes: ['Instagram', 'LinkedIn'], statusPauta: 'aguardando',
    tema: 'A química de quem entende de lavanderia',
    objetivo: 'Abrir o ano com o vídeo institucional de 1 minuto: apresentar a INA e os mais de 30 anos dentro das lavanderias profissionais.',
    direcionamento: 'Corte do vídeo institucional para Reels (até 60 s) e versão horizontal para o LinkedIn.\nLogo da INA no fechamento, com a assinatura da marca.',
    roteiro: 'Textos na tela:\n1. "Toda lavanderia tem alguém que sabe."\n2. "Desde 1994, a gente faz química para essa pessoa."\n3. "Produto certo, processo certo."\n4. Fechamento: "INA. A química de quem entende de lavanderia."',
    copy: '',
    legenda: 'Desde 1994, a gente aprende dentro das lavanderias: produto bom ajuda, mas o que resolve é o produto certo, usado do jeito certo, no processo certo.\n\nINA. A química de quem entende de lavanderia.',
    arquivos: []
  },
  {
    id: 'jan-manchas', data: '2027-01-07', formato: 'Carrossel', editoria: 'Lympa PRO Profissional · Ofício e técnica', redes: ['Instagram'], statusPauta: 'aguardando',
    tema: 'Cada mancha tem uma química',
    objetivo: 'Ensinar as seis famílias de manchas e a base química de cada uma, mostrando o saber técnico da marca para quem lava.',
    direcionamento: 'Carrossel de 8 slides.\nUma família de mancha por slide, com foto real da mancha na peça e o selo da base química.',
    copy: '1. Capa: "Cada mancha tem uma química."\n2. Vegetais (base ácida): café, chá, vinho, frutas, grama, terra.\n3. Proteicas (base alcalina): sangue, ovo, leite, molhos, chocolate.\n4. Graxosas (base ácida): batom, caneta, esmalte, graxa, desodorante.\n5. Duras (base solvente): piche, chiclete, parafina, adesivos.\n6. Coloridas (base alcalina): migração de cor, maquiagem, tinta.\n7. Açúcares (base neutra): doces, bebidas, refrigerante, suor leve.\n8. Fechamento: "Nunca misture ácido e alcalino na mesma mancha."',
    roteiro: '',
    legenda: 'Quem lava por profissão olha a mancha e já sabe de onde veio. Salve este guia para consultar na próxima peça difícil.\n\nQual mancha mais aparece na sua lavanderia?',
    arquivos: []
  },
  {
    id: 'jan-mancha-seca', data: '2027-01-09', formato: 'Reels', editoria: 'Lympa PRO Casa · Conhecimento', redes: ['Instagram'], statusPauta: 'aguardando',
    tema: 'Truque de lavanderia: mancha seca primeiro',
    objetivo: 'Levar um truque simples de lavanderia para quem cuida da roupa em casa, sem termo técnico.',
    direcionamento: 'Reels de 20 a 30 s, mão na massa.\nCamisa com mancha, aplicação do tira-manchas sobre a mancha seca, espera e lavagem normal.',
    roteiro: 'Textos na tela:\n1. "O erro que quase todo mundo comete com mancha."\n2. "Não molhe antes."\n3. "Aplique o tira-manchas direto na mancha seca."\n4. "Espere o tempo do rótulo e lave normalmente."\n5. Fechamento: "Truque de quem lava por profissão."',
    copy: '',
    legenda: 'Em lavanderia, a mancha recebe o produto antes da água. Parece detalhe, mas é o que separa uma peça salva de uma peça perdida.\n\nLympa PRO. Cuida mais. Cuida melhor.',
    arquivos: []
  },
  {
    id: 'jan-sigla', data: '2027-01-12', formato: 'Carrossel', editoria: 'INA · Institucional', redes: ['LinkedIn', 'Instagram'], statusPauta: 'aguardando',
    tema: 'O que a sigla INA quer dizer',
    objetivo: 'Explicar o nome Indústria Nacional Avançada e os alicerces da marca para clientes, parceiros e mercado.',
    direcionamento: 'Carrossel de 5 slides, tipográfico, na paleta da marca.\nUma letra gigante por slide.',
    copy: '1. Capa: "O que a sigla INA quer dizer."\n2. I · Indústria: fabrica e formula, com controle sobre cada composição.\n3. N · Nacional: feita para a realidade das lavanderias do país.\n4. A · Avançada: investimento em tecnologia e pesquisa.\n5. Fechamento: "O nome é novo. O ofício continua."',
    roteiro: '',
    legenda: 'Indústria, Nacional, Avançada. Três palavras que dizem o que a gente faz, para quem e como.\n\nINA. A química de quem entende de lavanderia.',
    arquivos: []
  },
  {
    id: 'jan-peca-volta', data: '2027-01-14', formato: 'Estático', editoria: 'Lympa PRO Profissional · O negócio da lavanderia', redes: ['Instagram', 'LinkedIn'], statusPauta: 'aguardando',
    tema: 'Peça que volta custa duas vezes',
    objetivo: 'Falar com o dono e o gestor: retrabalho é custo, e o processo certo reduz o retrabalho.',
    direcionamento: 'Post estático 4:5.\nPeça voltando ao balcão, com tom de negócio.',
    copy: 'Texto na arte: "Peça que volta custa duas vezes."',
    roteiro: '',
    legenda: 'Retrabalho consome produto, água, energia e a confiança do cliente. A gente entra na lavanderia, olha o processo e ajusta junto com a sua equipe.\n\nFale com um consultor Lympa PRO.',
    arquivos: []
  },
  {
    id: 'jan-branco', data: '2027-01-16', formato: 'Carrossel', editoria: 'Lympa PRO Casa · Longevidade', redes: ['Instagram'], statusPauta: 'aguardando',
    tema: 'Como manter o branco branco',
    objetivo: 'Mostrar cuidados simples que fazem a roupa branca durar mais.',
    direcionamento: 'Carrossel de 5 slides.\nFotos de roupa branca real, luz natural, varal e máquina de casa.',
    copy: '1. Capa: "O branco que dura."\n2. Separe as brancas das coloridas.\n3. Leia a etiqueta antes de lavar.\n4. Use a dose certa: mais sabão não é mais limpeza.\n5. Fechamento: "Roupa bem cuidada dura mais."',
    roteiro: '',
    legenda: 'O branco não precisa amarelar com o tempo. Alguns cuidados de lavanderia, feitos em casa, fazem toda a diferença.\n\nSalve para a próxima lavagem.',
    arquivos: []
  },
  {
    id: 'jan-quem-sabe', data: '2027-01-19', formato: 'Carrossel', editoria: 'Lympa PRO Profissional · Quem faz', redes: ['Instagram'], statusPauta: 'aguardando',
    tema: 'Toda lavanderia tem alguém que sabe',
    objetivo: 'Homenagear a lavadeira responsável e reconhecer quem ensina o ofício.',
    direcionamento: 'Carrossel de retratos reais de uma lavanderia cliente (com autorização de imagem).\nMãos, olhar sobre a peça, a bancada de tira-manchas.',
    copy: '1. Capa: "Toda lavanderia tem alguém que sabe."\n2. "Que olha a mancha e já sabe de onde veio."\n3. "Que separa a toalha do chão da toalha de banho."\n4. "Que sabe que uma peça cara não pode voltar."\n5. Fechamento: "É para essa pessoa que a gente faz química."',
    roteiro: '',
    legenda: 'Por trás de cada peça entregue certa existe um saber que raramente é visto. Marque aqui quem é essa pessoa na sua lavanderia.',
    arquivos: []
  },
  {
    id: 'jan-quiz', data: '2027-01-21', formato: 'Story', editoria: 'Lympa PRO Profissional · Ofício e técnica', redes: ['Instagram'], statusPauta: 'aguardando',
    tema: 'Quiz: ácido ou alcalino?',
    objetivo: 'Gerar interação com quem lava, testando o conhecimento sobre a base química das manchas.',
    direcionamento: 'Sequência de 4 stories com figurinha de enquete.\nFoto da mancha em cada story.',
    copy: '1. "Mancha de café: base ácida ou alcalina?"\n2. Resposta: ácida (mancha vegetal).\n3. "Mancha de sangue: base ácida ou alcalina?"\n4. Resposta: alcalina (mancha proteica).',
    roteiro: '',
    legenda: '',
    arquivos: []
  }
];
