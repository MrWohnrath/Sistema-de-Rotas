Attempting to perform the InitializeDefaultDrives operation on the 'FileSystem' provider failed.
# Rota Clara

Aplicação estática para planejar rotas de técnicos de campo. Os exemplos são fictícios e são carregados automaticamente no primeiro acesso.

## Como abrir

Abra `index.html` em um navegador moderno. Não há backend nem instalação. O planejamento e os cadastros ficam no `localStorage` do navegador.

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

A aplicação é estática e não precisa de build. Cadastros e arquivos importados ficam no armazenamento local do navegador e não são enviados ao repositório. O projeto inclui dados fictícios de demonstração; a planilha real não deve ser adicionada ao repositório.

