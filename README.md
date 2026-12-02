# Rota Clara

Aplicação estática para planejar rotas de técnicos de campo. Os exemplos são fictícios e são carregados automaticamente no primeiro acesso.

## Como abrir

Abra `index.html` em um navegador moderno. A versão publicada autentica os usuários e compartilha escolas, técnicos e parâmetros pelo Supabase. Uma cópia local de segurança também fica no navegador. O cálculo das rotas continua no dispositivo de cada usuário.

Para publicar gratuitamente, envie os arquivos desta pasta para um repositório GitHub e habilite GitHub Pages, ou publique a pasta em Netlify/Vercel como site estático.

## Importações

- Excel/CSV: `.xlsx`, `.xls` e `.csv`. A aplicação procura uma aba de atendimentos/escolas e uma aba `Técnicos` (ou `Equipe`). Colunas reconhecidas para atendimentos: `id_chamado`, `escola`, `categoria`, `prioridade`, `qtd_equipamentos`, `latitude`, `longitude` e `endereco`. Na aba de técnicos: `nome`, `latitude`, `longitude`, `status`, `saldo_historico_carga` e `endereco_base`, com aliases comuns. Há uma planilha modelo de atendimentos para baixar.
- Antes de importar, aparece uma prévia dos atendimentos e dos técnicos. Técnicos com o mesmo nome são atualizados; coordenadas, status, histórico ou endereço em branco mantêm os valores existentes. Para novos técnicos sem status, o sistema usa Ativo. Exclua um técnico pelo botão `×` ao lado do cadastro. Técnicos ativos precisam de latitude e longitude da base antes de gerar rotas.
- Google My Maps: exporte uma camada para KML ou o mapa para KMZ. Arraste ou selecione o arquivo. A aplicação lê os marcadores com coordenadas no próprio navegador, mostra uma prévia e associa por nome aos atendimentos que já existem. Marcadores não associados são adicionados como novos locais. KMZ é descompactado localmente.

O cache de coordenadas é local ao navegador. KML/KMZ sem marcadores do tipo ponto não podem fornecer coordenadas de escola para este planejador. Geometrias de linhas e polígonos são ignoradas.

## Planejamento

A heurística distribui primeiro os atendimentos de maior carga, equilibrando equipamentos, prioridade, histórico e quilômetros estimados. Cada visita é contabilizada como um deslocamento separado da base à escola e de volta à base. As quilometragens somadas por técnico representam o total desses deslocamentos individuais; não há trecho entre uma escola e outra no cálculo. Isso é uma heurística, não uma solução ótima garantida. A distância usa Haversine multiplicada pelo fator de tortuosidade e pode diferir bastante do trajeto viário real.

O painel `Cadastro de escolas` permite pesquisar, editar, incluir e excluir escolas. Cada visita tem um link próprio do Google Maps para o trajeto base → escola → base.

O Leaflet, os tiles do OpenStreetMap e as bibliotecas por CDN exigem internet. Os arquivos importados não são enviados pela aplicação a esses serviços. O botão Google Maps abre o serviço externo com os pontos da rota.

## Exportações e dados

O arquivo Excel exportado inclui `Resumo_Equipe`, `Rotas_Detalhadas` e `Alertas`. O histórico só é somado após clicar em consolidar e cada plano gerado é protegido contra consolidação duplicada. Os dados podem ser limpos pelo navegador; exporte resultados importantes para guardar uma cópia.

## Publicação no GitHub Pages

1. Envie index.html, README.md e .nojekyll para a raiz de um repositório GitHub.
2. No GitHub, abra **Settings → Pages**.
3. Em **Build and deployment**, escolha **Deploy from a branch**, branch main e pasta /(root).
4. Salve. O GitHub mostrará o endereço publicado nessa mesma tela.

A aplicação é estática e não precisa de build. Os arquivos importados são lidos no navegador; os registros resultantes são sincronizados com o banco Supabase depois da confirmação. O projeto inclui dados fictícios de demonstração; a planilha real não deve ser adicionada ao repositório.

## Acesso compartilhado (Supabase)

O esquema protegido está em `supabase/setup.sql` e o serviço de login por usuário em `supabase/functions/username-auth`. A página pede usuário e senha. A função associa o nome de usuário ao e-mail guardado na tabela privada do Supabase; o e-mail não fica no HTML público. O link de redefinição é enviado para esse e-mail.

Para ativar o acesso:

1. No Supabase, abra **SQL Editor**, cole e execute `supabase/setup.sql`.
2. Em **Authentication → Users**, convide o e-mail autorizado. A pessoa confirma o endereço e define a senha pelo link recebido.
3. No SQL Editor, associe o e-mail ao usuário, por exemplo: `insert into public.rota_clara_members (email, username) values ('email-da-conta@exemplo.com', 'admin') on conflict (email) do update set username = excluded.username;`. Troque o endereço de exemplo pelo e-mail convidado.
4. Publique a função com a Supabase CLI: `supabase login` e `supabase functions deploy username-auth --project-ref rywvogmqrxpfggqyjfha`.
5. Em **Authentication → URL Configuration**, permita `https://mrwohnrath.github.io/Sistema-de-Rotas/` como URL de redirecionamento para a redefinição de senha.
6. Acesse o site e entre com o usuário e a senha definidos no convite.

O app usa somente a chave publishable no navegador. As tabelas têm RLS e apenas os membros cadastrados podem ler ou alterar dados. A função usa a chave de serviço injetada no ambiente protegido do Supabase; ela nunca deve ser colocada no site ou no repositório. Se duas pessoas alterarem o mesmo estado ao mesmo tempo, a segunda gravação é bloqueada para evitar sobrescrever silenciosamente a primeira; recarregue a página para obter a versão mais recente.

