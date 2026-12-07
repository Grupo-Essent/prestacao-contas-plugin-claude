# Segurança

Este repositório é **público para leitura**, para que os colaboradores instalem o plugin pela URL, mas o uso é restrito a pessoas autorizadas (veja o `LICENSE`). Só membros autorizados da organização Grupo-Essent alteram a branch principal. Tudo o que entra aqui fica visível para qualquer pessoa na internet.

## Controles ativos

| Controle | Situação |
| --- | --- |
| Visibilidade | Público para leitura; Issues e Wiki desligados; pedidos e problemas só pelo desk |
| Verificação em duas etapas | Obrigatória na organização, só com métodos seguros (app autenticador, passkey, chave de segurança ou app do GitHub) |
| Proteção da `main` | Ruleset: mudanças só por pull request. PRs de outros desenvolvedores, inclusive administradores da organização, precisam de 1 aprovação; os mantenedores do plugin (time `mantenedores-plugin-claude`) mesclam os próprios PRs sem aprovação. Push direto, push forçado e exclusão da branch são bloqueados para todos |
| Varredura de segredos | Ativa, com bloqueio de push (push protection) |
| Conteúdo do plugin | Somente instruções; não contém token, senha, chave de API nem dado de cliente |
| Comando de conexão (`conector/`) | Único código que acessa o EssentJus. O token é digitado pelo próprio usuário no Terminal ou no Prompt de Comando, conferido com o servidor e guardado no cofre do sistema (Chaves do macOS ou DPAPI do Windows). Nunca vai para arquivo de configuração, linha de comando, conversa ou repositório. Mudanças nesta pasta exigem revisão de um mantenedor |

## O que nunca pode entrar no repositório

- Token de API do EssentJus, senhas, chaves, cookies ou arquivos `.env`.
- CPF, CNPJ de pessoa física, dados bancários, valores ou documentos de clientes e candidatos, inclusive em exemplos e mensagens de commit.
- Ids reais de entidades ou lançamentos usados em testes.
- Scripts que chamem a API do EssentJus ou leiam o token, exceto o comando oficial de conexão em `conector/`.

Se a varredura de segredos bloquear um push, não force a passagem: remova o dado do commit e fale com um administrador. Como o repositório é público, qualquer segredo enviado deve ser tratado como vazado, mesmo que removido logo em seguida.

## Como reportar um problema de segurança

1. Abra um chamado em https://desk.auvo.com.br/ com o assunto iniciado por **[SEGURANÇA] Plugin EssentJus**.
2. Descreva o que aconteceu, quando e o que foi exposto, sem copiar o segredo ou o dado pessoal no chamado.
3. Avise um administrador da organização Grupo-Essent pelo canal interno.

Não registre problemas de segurança em pull requests ou comentários: eles são públicos.

## Resposta a incidentes

| Situação | Ação imediata |
| --- | --- |
| Token do EssentJus exposto (chat, print, commit, e-mail) | O dono do token clica em Gerar novo token na sua página de usuário (o anterior deixa de valer) e roda o comando de conexão de novo |
| Segredo ou dado pessoal enviado ao repositório | Administrador remove o conteúdo, revoga o segredo na origem e avalia reescrever o histórico |
| Conta com acesso comprometida ou pessoa que deixou a equipe | Administrador remove o acesso na organização e revisa os últimos PRs e releases |
| Instrução maliciosa ou indevida no plugin | Não instalar a versão; publicar versão corrigida e avisar os colaboradores |

## Versões com suporte

Apenas a versão mais recente publicada em releases recebe correções.
