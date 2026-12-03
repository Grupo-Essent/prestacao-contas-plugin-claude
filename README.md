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

## Para colaboradores: instalar

1. Baixe o arquivo `essentjus-<versão>.plugin` da última release deste repositório (ou receba da equipe de desenvolvimento).
2. Abra o arquivo no Claude e confirme a instalação.
3. Numa conversa nova, peça "configure o EssentJus" e siga os passos para adicionar o conector com o seu token.

Quem tem acesso a este repositório no GitHub e usa o Claude Code também pode adicionar o marketplace: `/plugin marketplace add Grupo-Essent/prestacao-contas-plugin-claude` e depois `/plugin install essentjus@prestacao-contas`.

## Para a equipe de desenvolvimento: atualizar

Mudanças entram por chamado e saem como nova versão. Veja `CONTRIBUTING.md`. Em resumo:

```bash
# depois de alterar plugins/essentjus e registrar a versão no CHANGELOG
scripts/empacotar.sh
git tag v<versão> && git push --tags
gh release create v<versão> dist/essentjus-<versão>.plugin --notes-file <notas>
```

## Segurança e licença

Repositório privado e de acesso restrito a pessoas autorizadas. Uso e distribuição regidos pelo `LICENSE` (uso restrito e confidencial). Controles, o que nunca pode ser enviado e como reportar problemas: `SECURITY.md`.

## Regras que o plugin aplica

- MCP como canal preferencial; navegador só como opção explícita e desaconselhada.
- Toda gravação no EssentJus passa por prévia e confirmação do usuário.
- Pedido que o MCP não atende vira chamado de melhoria; nada é alterado no computador do colaborador.
- Scripts locais só processam arquivos, sem rede, sem API e sem token.
