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

O plugin é distribuído pela organização Essent no Claude (Organization settings > Plugins & skills, sincronizado com este repositório). Colaboradores não precisam de acesso ao GitHub.

1. O plugin aparece instalado em Customize (Personalizar) > Plugins (ou em Discover/Descobrir, conforme a disponibilidade definida pelo administrador).
2. Numa conversa nova, peça "configure o EssentJus" e siga os passos para adicionar o conector com o seu token.
3. Peça "teste a conexão com o EssentJus".

Sem a organização, o arquivo `essentjus-<versão>.plugin` de cada release continua disponível para instalação manual.

Desenvolvedores com acesso a este repositório também podem usar no Claude Code: `/plugin marketplace add Grupo-Essent/prestacao-contas-plugin-claude` e `/plugin install essentjus@prestacao-contas`.

## Para a equipe de desenvolvimento: atualizar

Mudanças entram por chamado e saem como nova versão. Veja `CONTRIBUTING.md`. Em resumo:

```bash
# depois de alterar plugins/essentjus e registrar a versão no CHANGELOG
scripts/empacotar.sh
git tag v<versão> && git push --tags
gh release create v<versão> dist/essentjus-<versão>.plugin --notes-file <notas>
```

## Sincronização com o Claude

- A organização no Claude acompanha a branch padrão (`main`) com sincronização automática: cada PR aprovado e mesclado publica a nova versão para todos.
- A `main` é protegida: só recebe mudanças por PR com 1 aprovação de outra pessoa com escrita (time essent), inclusive para administradores.
- Requisitos do repositório para a sincronização: continuar privado, listar plugins por caminho relativo (`./plugins/...`) e não ter pasta `bin/` na raiz de um plugin.

## Regras que o plugin aplica

- MCP como canal preferencial; navegador só como opção explícita e desaconselhada.
- Toda gravação no EssentJus passa por prévia e confirmação do usuário.
- Pedido que o MCP não atende vira chamado de melhoria; nada é alterado no computador do colaborador.
- Scripts locais só processam arquivos, sem rede, sem API e sem token.
