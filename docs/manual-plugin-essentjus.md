# Manual do Plugin EssentJus no Claude

Instalação e uso · Plugin essentjus 0.3.5 · Atualizado em 04/12/2026

## O que é o plugin

O plugin EssentJus ensina o Claude a trabalhar com o EssentJus: consultar entidades, lançamentos, pendências, conciliação e a base de conhecimento eleitoral, e lançar despesas e receitas com prévia e sua confirmação. Você instala o plugin uma vez; a conexão com o EssentJus, as regras de segurança e os detalhes técnicos ficam por conta dele.

O plugin funciona no **Cowork**, no Claude Desktop. Ele não é usado nas conversas do Chat.

## Antes de começar

- [ ] Claude Desktop instalado e aberto com a sua conta.
- [ ] Usuário ativo no EssentJus, com acesso às entidades com que você trabalha.
- [ ] Acesso à sua página de usuário no EssentJus, onde fica o **Token plugin claude** que você vai copiar na etapa de conexão.

O token é pessoal. Não use o de outra pessoa e não o envie a ninguém.

## Instalar o plugin

A instalação leva cerca de um minuto. Você só precisa do endereço do plugin, que já está neste manual. Os nomes de botões abaixo são os do Claude Desktop em português.

1. Na barra lateral do Claude Desktop, clique em **Plugins**.
   ![Barra lateral do Claude Desktop com a opção Plugins indicada.](img/instalar-1.png "7.5")
2. Na tela **Plugins**, clique em **Adicionar**.
   ![Tela Plugins com o botão Adicionar indicado.](img/instalar-2.png "14")
3. No menu que abrir, escolha **Adicionar marketplace**.
   ![Menu Adicionar com a opção Adicionar marketplace indicada.](img/instalar-3.png "10")
4. Na janela **Adicionar marketplace**, escolha **Adicionar de um repositório**.
   ![Janela Adicionar marketplace com a opção Adicionar de um repositório indicada.](img/instalar-4.png "10")
5. No campo **URL**, cole o endereço do plugin `Grupo-Essent/prestacao-contas-plugin-claude` e clique na opção que aparece com esse mesmo texto.
   ![Campo URL com o endereço do plugin digitado e a opção correspondente indicada.](img/instalar-5.png "9")
6. Clique em **Sincronizar**.
   ![Janela com o endereço preenchido e o botão Sincronizar indicado.](img/instalar-6.png "8.5")
7. Se aparecer o aviso **Marketplace adicionado**, feche-o no **X**. A sincronização automática que ele oferece exige uma autorização extra e não é necessária: as versões novas são instaladas como explica a seção **Atualizar o plugin**.
   ![Aviso Marketplace adicionado, que pode ser fechado no X.](img/instalar-7.png "6.5")
8. Na tela **Plugins**, clique em **Essentjus**, que aparece com a origem `prestacao-contas-plugin-claude`.
   ![Tela Plugins com o Essentjus indicado.](img/instalar-8.png "13")
9. Na página do Essentjus, clique em **Adicionar**.
   ![Página do plugin Essentjus com o botão Adicionar indicado.](img/instalar-9.png "13")
10. Confira que o botão mudou para **Adicionado**. Pronto: o plugin está instalado.
   ![Página do plugin Essentjus com a indicação Adicionado.](img/instalar-10.png "13")

**Não conseguiu adicionar pelo endereço?** Peça à equipe o arquivo `essentjus-<versão>.plugin` e, na tela **Plugins**, use **Adicionar > Fazer upload de plugin**. Nesse caso, cada versão nova precisa ser instalada de novo pelo arquivo.

## Conectar ao EssentJus

Depois de instalado, o próprio plugin conduz a conexão. Você só segue o que o Claude mostrar.

1. No Claude Desktop, abra uma tarefa nova no **Cowork**.
2. Escreva: **configure o EssentJus**.
3. Siga os passos que o Claude apresentar. Quando ele pedir o token, abra o EssentJus, clique no seu nome no canto superior direito para abrir a sua página de usuário e clique em **Copiar** ao lado de **Token plugin claude**. Cole no formulário indicado pelo Claude.
   > **[PRINT img/conectar-token.png]** Tarefa do Cowork com o formulário em que o Claude pede o token, campo vazio. Não capturar nenhum token preenchido.
4. Quando terminar, abra outra tarefa nova e escreva: **teste a conexão com o EssentJus**. O Claude responde com um trecho da base de conhecimento e a lista das suas entidades.

A sua página de usuário tem o endereço `app.essentjus.com.br/usuarios/<seu ID>`. Por exemplo, a do usuário de ID 10209 é `app.essentjus.com.br/usuarios/10209`. Use o **Token plugin claude**, e não o Token de Integração.

![Página de usuário no EssentJus com o Token plugin claude destacado. Nome, e-mail e token foram ocultados nesta imagem.](img/token-plugin-claude.png)

Essa página mostra o token por inteiro. Não compartilhe a tela nem tire print dela sem esconder o token.

Cole o token apenas no formulário indicado pelo Claude, nunca na conversa. Se ele aparecer no chat por engano, gere um novo token no EssentJus.

Você faz a conexão uma vez. Ela continua valendo nas próximas tarefas e nas atualizações do plugin.

## Usar no dia a dia

Trabalhe numa tarefa do Cowork e peça em português, citando a entidade (nome, CNPJ ou CPF) e o período.

| Exemplo de pedido | O que o Claude entrega |
| --- | --- |
| Quais entidades eu acesso? | Lista com nome, CNPJ e UF |
| Totais de receitas, despesas e saldo da entidade X em outubro de 2026 | Resumo do período |
| Revise a prestação de contas da entidade X de agosto a outubro | Relatório com pendências, lançamentos sem comprovante, auditoria e conciliação |
| Lance esta nota fiscal como despesa da entidade X | Prévia do lançamento para você conferir antes de gravar |
| O que diz a base sobre nota explicativa? | Trecho da base com a fonte |
| Onde fica no sistema o cadastro de doador originário? | Caminho no menu e link da tela |

O Claude **nunca grava** sem antes mostrar a prévia e receber a sua confirmação. Confira valores, datas, fornecedor ou doador, conta e entidade antes de responder "confirmo".

Para tarefas repetitivas com planilhas e exportações, o Claude pode propor um script no seu computador para economizar tempo. Ele só cria com a sua autorização.

## Atualizar o plugin

Quando a equipe avisar que saiu uma versão nova:

1. Abra **Plugins** e, no menu do marketplace `prestacao-contas-plugin-claude`, escolha **Verificar atualizações**.
   > **[PRINT img/atualizar-1.png]** Menu do marketplace `prestacao-contas-plugin-claude` com a opção **Verificar atualizações** indicada.
2. Abra o **Essentjus** e clique em **Atualizar**, ao lado de **Adicionado**.

A versão nova vale nas tarefas abertas depois da atualização. Não edite os arquivos do plugin no seu computador.

## Segurança

- O token do EssentJus vale como senha. Não cole em chat, e-mail, print ou planilha.
- Se o token vazar, clique em **Gerar novo token** ao lado de **Token plugin claude** na sua página de usuário (o antigo deixa de valer) e peça ao Claude: **configure o EssentJus**.
- O uso do plugin é restrito a colaboradores autorizados da Essent Jus.

## Problemas comuns

| O que aconteceu | O que fazer |
| --- | --- |
| O Essentjus não aparece depois de adicionar o endereço | Confira se colou `Grupo-Essent/prestacao-contas-plugin-claude` sem espaços e use **Verificar atualizações** no menu do marketplace |
| O Claude diz que não encontra o EssentJus | Na tarefa do Cowork, peça **configure o EssentJus** e siga os passos |
| Aparece erro de autorização ou 401 | O token mudou ou expirou: copie o **Token plugin claude** atual na sua página de usuário e peça **configure o EssentJus** |
| "Entidade não encontrada" | Seu usuário não tem vínculo com essa entidade: peça ao administrador do EssentJus |
| Funcionou e parou depois de um tempo | Alguém gerou um token novo para o seu usuário ou a versão do plugin mudou: peça **teste a conexão com o EssentJus** e siga a orientação |

Em qualquer outro problema, peça ao Claude: **diagnostique a conexão com o EssentJus**.

## Precisa de algo que o plugin não faz?

Quando um pedido não puder ser atendido, o Claude explica o limite e oferece montar o texto de um chamado de melhoria. Registre o chamado em [desk.auvo.com.br](https://desk.auvo.com.br/). A equipe de desenvolvimento avalia, publica uma versão nova e avisa para você atualizar o plugin.
