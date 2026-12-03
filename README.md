# prestacao-contas-plugin-claude

Repositório oficial do plugin **essentjus** para o Claude, usado pelos colaboradores da Essent Jus na prestação de contas eleitoral com o EssentJus.

O plugin traz instruções (skills). A conexão com o EssentJus é o conector MCP de cada colaborador, configurado com o token pessoal: o repositório não contém token, senha nem dado de cliente.

## Estrutura

| Caminho | Conteúdo |
| --- | --- |
| `.claude-plugin/marketplace.json` | Índice de marketplace (nome `prestacao-contas`) que lista o plugin |
| `plugins/essentjus/` | O plugin: manifesto, README e skills |
| `plugins/essentjus/skills/` | essentjus-uso, essentjus-configurar, essentjus-revisao-prestacao, essentjus-lancamento, essentjus-melhoria, essentjus-automacao |
| `scripts/empacotar.sh` | Confere versões e changelog, valida e gera `dist/essentjus-<versão>.plugin` |
| `docs/manual-plugin-essentjus.pdf` | Manual do colaborador na folha timbrada da Essent Jus |
| `docs/manual-plugin-essentjus.md` | Texto-fonte do manual |
| `docs/img/` | Imagens do manual (dados pessoais e token ocultados) |
| `scripts/gerar_manual_pdf.py` | Gera o manual em DOCX/PDF sobre a folha timbrada |
| `CHANGELOG.md` | Histórico de versões |
| `CONTRIBUTING.md` | Fluxo de chamado, alteração, versão e publicação |

## Para colaboradores: instalar e atualizar

**Manual do colaborador (PDF, folha timbrada):** [docs/manual-plugin-essentjus.pdf](docs/manual-plugin-essentjus.pdf). Texto-fonte: [docs/manual-plugin-essentjus.md](docs/manual-plugin-essentjus.md).

Não é preciso conta no GitHub.

1. No Claude Desktop, abra Customize (Personalizar) > Plugins e escolha **Add marketplace**.
2. Informe `Grupo-Essent/prestacao-contas-plugin-claude` (ou `https://github.com/Grupo-Essent/prestacao-contas-plugin-claude`).
3. Instale o plugin **essentjus** que aparece na lista.
4. Numa tarefa nova do Cowork, peça "configure o EssentJus" e siga os passos para adicionar o conector com o seu token. Depois peça "teste a conexão com o EssentJus".
5. Quando a equipe anunciar uma versão nova, abra o marketplace em Customize > Plugins e clique em **Update**.

Alternativa sem marketplace: baixe o arquivo `essentjus-<versão>.plugin` da release mais recente e envie em Customize > Plugins.

O plugin funciona no Cowork e no Claude Code; não é usado no Chat. Não edite os arquivos instalados.

No Claude Code: `/plugin marketplace add Grupo-Essent/prestacao-contas-plugin-claude` e `/plugin install essentjus@prestacao-contas`.

## Para a equipe de desenvolvimento: atualizar

Mudanças entram por chamado e saem como nova versão. Veja `CONTRIBUTING.md`. Em resumo:

```bash
# depois de alterar plugins/essentjus e registrar a versão no CHANGELOG
scripts/empacotar.sh
git tag v<versão> && git push --tags
gh release create v<versão> dist/essentjus-<versão>.plugin --notes-file <notas>
```

## Distribuição

- Os colaboradores instalam e atualizam pelo marketplace deste repositório (branch `main`). Cada versão mesclada fica disponível pelo botão **Update**.
- Cada versão também é publicada como release `v<versão>`, com o arquivo `essentjus-<versão>.plugin` anexado, como alternativa.
- A `main` é protegida por ruleset: só recebe mudanças por PR. PRs de outros desenvolvedores precisam de 1 aprovação; os mantenedores do plugin (time `mantenedores-plugin-claude`) mesclam os próprios PRs sem aprovação. Push direto, push forçado e exclusão da branch são bloqueados.
- Plano individual no Claude não tem sincronização pela organização. Se a Essent passar a um plano Team ou Enterprise, a sincronização pela organização exige repositório privado ou interno.

## Segurança e licença

Repositório público para leitura; uso restrito a pessoas autorizadas e alterações só por membros autorizados da organização. Uso e distribuição regidos pelo `LICENSE` (visibilidade pública não concede licença). Controles, o que nunca pode ser enviado e como reportar problemas: `SECURITY.md`.

## Regras que o plugin aplica

- MCP como canal preferencial; navegador só como opção explícita e desaconselhada.
- Toda gravação no EssentJus passa por prévia e confirmação do usuário.
- Pedido que o MCP não atende vira chamado de melhoria; nada é alterado no computador do colaborador.
- Scripts locais só processam arquivos, sem rede, sem API e sem token.
