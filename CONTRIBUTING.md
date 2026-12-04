# Como o plugin evolui

O plugin funciona como um sistema com ciclo de versões: chamado, alteração, revisão, publicação e instalação pelos colaboradores. Nenhuma mudança é feita direto no computador de um colaborador.

## 1. Entrada: chamado

- Toda mudança começa por um chamado no sistema de chamados da equipe de desenvolvimento: https://desk.auvo.com.br/
- O próprio plugin gera o texto do chamado (skill `essentjus-melhoria`) quando o MCP não atende um pedido, quando uma ferramenta falha ou quando uma automação local se mostra útil para todos.
- Tipos: nova função, correção, ajuste nas instruções, script/ferramenta.
- Mudanças que exigem nova ferramenta ou parâmetro no servidor MCP do EssentJus são encaminhadas também ao time do EssentJus; o plugin só é atualizado depois que o servidor publicar a mudança.

## 2. Alteração

1. Crie uma branch a partir de `main`: `chamado-<número>-<resumo>`.
2. Altere somente `plugins/essentjus/` e os arquivos de apoio.
3. Regras para skills:
   - instruções para o Claude, no imperativo, em português;
   - descrição em terceira pessoa com frases que disparam a skill;
   - nenhum token, senha, CPF, dado bancário ou dado de cliente;
   - não autorizar gravação no EssentJus sem prévia e confirmação;
   - não autorizar scripts que acessem a API do EssentJus ou usem o token.
4. Atualize a versão em `plugins/essentjus/.claude-plugin/plugin.json` e em `.claude-plugin/marketplace.json`:
   - PATCH (0.3.x): ajuste de texto ou correção sem mudar comportamento;
   - MINOR (0.x.0): nova skill, nova regra ou novo roteiro;
   - MAJOR (x.0.0): mudança que exige ação dos colaboradores (por exemplo, reconfigurar o conector).
5. Registre a versão no `CHANGELOG.md` e no histórico do `plugins/essentjus/README.md`.
6. Se a mudança altera o que o colaborador faz (instalação, uso, atualização), atualize `docs/manual-plugin-essentjus.md` (versão e data no subtítulo) e regenere o PDF:
   `python3 scripts/gerar_manual_pdf.py docs/manual-plugin-essentjus.md <folha-timbrada-jus.docx> /tmp/manual.docx` e converta com `soffice --headless --convert-to pdf /tmp/manual.docx`, salvando em `docs/manual-plugin-essentjus.pdf`. A folha timbrada (.docx) fica fora do repositório, com a equipe; o PDF usa a fonte Blinker, que precisa estar instalada.
   Prints ainda não capturados ficam marcados no manual como `> **[PRINT n · img/<arquivo>.png]** <o que a tela deve mostrar>`, que viram caixas tracejadas no PDF. Para incluir o print, salve a imagem em `docs/img/` com o nome indicado, já sem nome, e-mail, token ou dados de clientes, e troque a linha por `![legenda](img/<arquivo>.png "8")` com o mesmo recuo (o número entre aspas é a largura em cm; sem ele, 12,5 cm).

## 3. Revisão

1. Rode `scripts/empacotar.sh`. Ele falha se as versões não baterem, se faltar a linha no CHANGELOG ou se a validação oficial falhar.
2. Instale o `.plugin` gerado num Claude de teste e rode, no mínimo:
   - "teste a conexão com o EssentJus";
   - um pedido de consulta da área alterada;
   - para mudanças em gravação: até a prévia, sem confirmar.
3. Abra o pull request com o número do chamado e o resultado dos testes.
   - PR de outro desenvolvedor (inclusive administradores da organização): precisa de 1 aprovação de um mantenedor ou de outra pessoa com escrita; novo push depois da aprovação exige nova aprovação.
   - PR de mantenedor do plugin (time `mantenedores-plugin-claude`): o próprio mantenedor mescla depois da verificação, sem aprovação.

## 4. Publicação

1. Faça o merge em `main`.
2. Na `main` atualizada, rode `scripts/empacotar.sh`, crie a tag `v<versão>` e a release no GitHub com o arquivo `dist/essentjus-<versão>.plugin` anexado e as notas do CHANGELOG.
3. Avise os colaboradores pelo canal interno, com a versão e o que mudou, para usarem **Verificar atualizações** no menu do marketplace e **Atualizar** na página do Essentjus (tela **Plugins**). Quem não usa o marketplace baixa o arquivo da release.
4. Responda o chamado com a versão em que a mudança entrou.

## 5. Instalação pelos colaboradores

- Atualizam por **Verificar atualizações** no menu do marketplace `prestacao-contas-plugin-claude` e pelo botão **Atualizar** na página do Essentjus, na tela **Plugins**. As mudanças valem em tarefas novas.
- Lembre: o repositório é público. Nada que não possa ser lido por qualquer pessoa pode entrar nele.
- Não editam os arquivos instalados. Ajustes locais se perdem na próxima versão.
