# Manual do Plugin EssentJus no Claude

Instalação e uso · Plugin essentjus 0.3.4 · Atualizado em 04/12/2026

## O que é o plugin

O plugin EssentJus ensina o Claude a trabalhar com o EssentJus: consultar entidades, lançamentos, pendências, conciliação e a base de conhecimento eleitoral, e lançar despesas e receitas com prévia e sua confirmação. Você instala o plugin uma vez; a conexão com o EssentJus, as regras de segurança e os detalhes técnicos ficam por conta dele.

O plugin funciona no **Cowork**, no Claude Desktop. Ele não é usado nas conversas do Chat.

## Antes de começar

- [ ] Claude Desktop instalado e aberto com a sua conta.
- [ ] Usuário ativo no EssentJus, com acesso às entidades com que você trabalha.
- [ ] Acesso à sua página de usuário no EssentJus, onde fica o **Token plugin claude** que você vai copiar na etapa de conexão.

O token é pessoal. Não use o de outra pessoa e não o envie a ninguém.

## Instalar o plugin

A instalação leva cerca de um minuto. Você só precisa do endereço do plugin, que já está neste manual.

1. No Claude Desktop, abra **Customize (Personalizar)** na barra lateral e depois **Plugins**.
   > **[PRINT 1 · img/instalar-1.png]** Claude Desktop com **Customize** destacado na barra lateral e a tela **Plugins** aberta. Ocultar nome, e-mail e conversas da barra lateral.
2. Escolha **Add marketplace**.
   > **[PRINT 2 · img/instalar-2.png]** Tela **Plugins** com o botão **Add marketplace** destacado e a janela de endereço aberta, campo vazio.
3. No campo de endereço, digite `Grupo-Essent/prestacao-contas-plugin-claude` e confirme.
   > **[PRINT 3 · img/instalar-3.png]** Janela **Add marketplace** com `Grupo-Essent/prestacao-contas-plugin-claude` digitado e o botão de confirmar destacado.
4. Na lista de plugins, encontre **essentjus** e clique em **Install**.
   > **[PRINT 4 · img/instalar-4.png]** Lista do marketplace **prestacao-contas** com o plugin **essentjus** e o botão **Install** destacado.
5. Confira em **Customize > Plugins** que o essentjus aparece como instalado.
   > **[PRINT 5 · img/instalar-5.png]** **Customize > Plugins** com o **essentjus** marcado como instalado. Ocultar outros plugins que não sejam da Essent Jus.

**Não conseguiu adicionar pelo endereço?** Peça à equipe o arquivo `essentjus-<versão>.plugin` e use a opção de enviar arquivo em **Customize > Plugins**. Nesse caso, cada versão nova precisa ser instalada de novo pelo arquivo.

## Conectar ao EssentJus

Depois de instalado, o próprio plugin conduz a conexão. Você só segue o que o Claude mostrar.

1. No Claude Desktop, abra uma tarefa nova no **Cowork**.
2. Escreva: **configure o EssentJus**.
3. Siga os passos que o Claude apresentar. Quando ele pedir o token, abra o EssentJus, clique no seu nome no canto superior direito para abrir a sua página de usuário e clique em **Copiar** ao lado de **Token plugin claude**. Cole no formulário indicado pelo Claude.
   > **[PRINT 6 · img/conectar-token.png]** Tarefa do Cowork com o formulário em que o Claude pede o token, campo vazio. Não capturar nenhum token preenchido.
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

Quando a equipe anunciar uma versão nova, abra **Customize > Plugins**, selecione o marketplace **prestacao-contas** e clique em **Update**. A versão nova vale nas tarefas abertas depois da atualização. Não edite os arquivos do plugin no seu computador.

> **[PRINT 7 · img/atualizar.png]** **Customize > Plugins** com o marketplace **prestacao-contas** selecionado e o botão **Update** destacado.

## Segurança

- O token do EssentJus vale como senha. Não cole em chat, e-mail, print ou planilha.
- Se o token vazar, clique em **Gerar novo token** ao lado de **Token plugin claude** na sua página de usuário (o antigo deixa de valer) e peça ao Claude: **configure o EssentJus**.
- O uso do plugin é restrito a colaboradores autorizados da Essent Jus.

## Problemas comuns

| O que aconteceu | O que fazer |
| --- | --- |
| O essentjus não aparece depois de adicionar o endereço | Confira se digitou `Grupo-Essent/prestacao-contas-plugin-claude` sem espaços e clique em **Update** em **prestacao-contas** |
| O Claude diz que não encontra o EssentJus | Na tarefa do Cowork, peça **configure o EssentJus** e siga os passos |
| Aparece erro de autorização ou 401 | O token mudou ou expirou: copie o **Token plugin claude** atual na sua página de usuário e peça **configure o EssentJus** |
| "Entidade não encontrada" | Seu usuário não tem vínculo com essa entidade: peça ao administrador do EssentJus |
| Funcionou e parou depois de um tempo | Alguém gerou um token novo para o seu usuário ou a versão do plugin mudou: peça **teste a conexão com o EssentJus** e siga a orientação |

Em qualquer outro problema, peça ao Claude: **diagnostique a conexão com o EssentJus**.

## Precisa de algo que o plugin não faz?

Quando um pedido não puder ser atendido, o Claude explica o limite e oferece montar o texto de um chamado de melhoria. Registre o chamado em [desk.auvo.com.br](https://desk.auvo.com.br/). A equipe de desenvolvimento avalia, publica uma versão nova e avisa para você clicar em **Update**.
