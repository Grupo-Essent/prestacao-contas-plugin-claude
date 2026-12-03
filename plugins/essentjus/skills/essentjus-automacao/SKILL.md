---
name: essentjus-automacao
description: Identifica tarefas repetitivas no trabalho com o EssentJus e cria scripts locais (Python ou shell) que processam arquivos sem consumir tokens. Use quando a mesma sequência de passos se repetir, quando a análise envolver muitas páginas ou centenas de lançamentos, ou quando o usuário pedir "automatize isso", "crie um script", "faça isso sem gastar tokens", "processe a exportação", "gere esse relatório todo mês".
---

# Automação local para economizar tokens

Objetivo: tirar do chat o trabalho mecânico e repetitivo. O Claude identifica o padrão, cria um script que roda no computador do usuário e passa a usar o resultado do script, em vez de processar os dados linha a linha na conversa.

## Limites (não negociáveis)

- Scripts locais **só processam arquivos**: exportações XLSX do EssentJus, planilhas e relatórios que o usuário já tem.
- Nenhum script chama a API do EssentJus, abre conexão de rede, lê ou guarda o token, ou grava no EssentJus. Consultas e gravações continuam pelo MCP, com prévia e confirmação.
- Nunca altere nem apague os arquivos de origem: grave o resultado em arquivo novo.
- Não coloque scripts dentro da pasta do plugin e não edite o plugin.
- O que for útil a todos os colaboradores, ou exigir acesso ao EssentJus, vira chamado de melhoria (skill `essentjus-melhoria`), com o script anexado como proposta. A equipe de desenvolvimento decide se entra no plugin ou se vira ferramenta nova no MCP.

## 1. Identificar o padrão

Considere automatizar quando ocorrer pelo menos um destes sinais:

- A mesma sequência de passos foi pedida 2 ou mais vezes (na conversa ou pelo relato do usuário: "todo mês eu faço isso").
- A tarefa exige percorrer mais de 3 páginas de uma listagem ou tratar mais de 100 registros.
- O trabalho é transformação mecânica: somar, agrupar, filtrar, cruzar duas planilhas, conferir totais, montar tabela no mesmo formato.
- O resultado é um arquivo (planilha, CSV, relatório) que será gerado de novo em outro período ou entidade.

Não automatize: decisões que dependem de julgamento, interpretação de regra eleitoral (use a base de conhecimento) ou qualquer gravação.

Ao identificar, diga ao usuário em uma ou duas frases: qual padrão viu, o que o script faria e quanto trabalho de chat evita. Pergunte se pode criar. Não crie sem o sim do usuário.

## 2. Obter os dados sem gastar tokens

- Para volume, peça a exportação pelo MCP: `solicitar_exportacao` (receitas, despesas, lançamentos ou pessoas), com pedido explícito do usuário, e acompanhe com `consultar_processamento`. Peça ao usuário o arquivo baixado, ou o caminho dele no computador.
- Para planilhas de importação, use `obter_modelo_planilha` e gere o arquivo preenchido pelo script; a gravação continua por prévia e `confirmar_importacao_planilha`.
- Não leia o XLSX inteiro na conversa. Leia só o cabeçalho e algumas linhas para conhecer as colunas; o resto é com o script.

## 3. Criar o script

- Só crie e rode scripts se a sessão tiver acesso a um terminal ou a uma pasta do computador do usuário. Sem isso, entregue o arquivo do script para download e explique como rodar.
- Pasta de trabalho: pergunte onde guardar. Sugestão: `~/EssentJus/automacoes/` (Mac) ou `%USERPROFILE%\EssentJus\automacoes\` (Windows). Uma subpasta por automação.
- Linguagem: Python 3 de preferência (mais portátil entre Mac e Windows); shell só para encadear comandos simples no Mac. Use biblioteca padrão; para XLSX, `openpyxl`. Se faltar, peça permissão antes de instalar.
- Estrutura obrigatória:
  - cabeçalho com finalidade, autor ("gerado pelo Claude"), data, versão e exemplo de uso;
  - parâmetros por linha de comando (arquivo de entrada, período, entidade, saída), nunca valores fixos no código;
  - validação das colunas esperadas, com mensagem clara se o arquivo mudou de formato;
  - saída em arquivo novo (XLSX ou CSV) e um resumo curto no terminal (totais, quantidade de linhas, divergências);
  - totais conferidos: soma das partes igual ao total, com aviso quando não fechar.
- Crie ao lado um `LEIA-ME.md` com: o que faz, como rodar, entradas, saídas e limites.

## 4. Testar e usar

1. Rode primeiro numa cópia ou num arquivo pequeno e mostre o resumo ao usuário.
2. Confira 2 ou 3 valores do resultado contra o MCP ou o arquivo original antes de confiar no script.
3. Nas próximas vezes, rode o script e leve para a conversa só o resumo e as exceções, não as linhas.

## 5. Encaminhar para a equipe

Se a automação servir a outros colaboradores, ou se ela só fizer sentido com acesso direto ao EssentJus, prepare o chamado pela skill `essentjus-melhoria`, tipo "script/ferramenta", com o padrão identificado, o ganho estimado e o script anexado. A versão oficial chega a todos por atualização do plugin.
