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
| `CHANGELOG.md` | Histórico de versões |
| `CONTRIBUTING.md` | Fluxo de chamado, alteração, versão e publicação |

## Para colaboradores: instalar e atualizar

O plugin é distribuído como arquivo. Colaboradores não precisam de acesso ao GitHub.

1. Receba da equipe de desenvolvimento o arquivo `essentjus-<versão>.plugin` da versão atual.
2. No Claude Desktop, abra Customize (Personalizar) > Plugins, use a opção de enviar arquivo (upload) e selecione o arquivo.
3. Numa tarefa nova do Cowork, peça "configure o EssentJus" e siga os passos para adicionar o conector com o seu token. Depois peça "teste a conexão com o EssentJus".
4. A cada nova versão anunciada, instale o arquivo novo. Se o Claude não substituir a versão anterior, desinstale a antiga em Customize > Plugins antes.

O plugin funciona no Cowork e no Claude Code; não é usado no Chat. Não edite os arquivos instalados.

Desenvolvedores com acesso a este repositório também podem usar no Claude Code: `/plugin marketplace add Grupo-Essent/prestacao-contas-plugin-claude` e `/plugin install essentjus@prestacao-contas`.

## Para a equipe de desenvolvimento: atualizar

Mudanças entram por chamado e saem como nova versão. Veja `CONTRIBUTING.md`. Em resumo:

```bash
# depois de alterar plugins/essentjus e registrar a versão no CHANGELOG
scripts/empacotar.sh
git tag v<versão> && git push --tags
gh release create v<versão> dist/essentjus-<versão>.plugin --notes-file <notas>
```

## Distribuição

- A fonte oficial de cada versão é a release do GitHub `v<versão>`, com o arquivo `essentjus-<versão>.plugin` anexado.
- A equipe de desenvolvimento envia o arquivo aos colaboradores pelo canal interno e avisa o que mudou.
- A `main` é protegida por ruleset: só recebe mudanças por PR. PRs de outros desenvolvedores precisam de 1 aprovação; os mantenedores do plugin (time `mantenedores-plugin-claude`) mesclam os próprios PRs sem aprovação. Push direto, push forçado e exclusão da branch são bloqueados.
- Plano individual no Claude não tem sincronização pela organização. Se a Essent passar a um plano Team ou Enterprise, o repositório já atende aos requisitos de sincronização (privado, plugin por caminho relativo, sem `bin/`).

## Segurança e licença

Repositório privado e de acesso restrito a pessoas autorizadas. Uso e distribuição regidos pelo `LICENSE` (uso restrito e confidencial). Controles, o que nunca pode ser enviado e como reportar problemas: `SECURITY.md`.

## Regras que o plugin aplica

- MCP como canal preferencial; navegador só como opção explícita e desaconselhada.
- Toda gravação no EssentJus passa por prévia e confirmação do usuário.
- Pedido que o MCP não atende vira chamado de melhoria; nada é alterado no computador do colaborador.
- Scripts locais só processam arquivos, sem rede, sem API e sem token.
