# Status line customizada do Claude Code

Status line de duas linhas para o Claude Code:

```
🤖 Sonnet 5 [high] | 🧠 62% | 💰 $1.23
📁 projects | 🌿 main | 📊 ████████░░ 83% | ⏰ 16:02 (UTC-3)
```

- **Linha 1**: modelo + effort, uso de contexto (número colorido, sem barra) e custo da sessão.
- **Linha 2**: nome do diretório atual, branch git, barra de uso do rate limit (10 caracteres, `█`/`░`) e horário de reset do limite de 5h em UTC-3.
- Cores dinâmicas (contexto e rate limit): verde 0–49%, amarelo 50–79%, vermelho 80%+.

## Opção 1 — Copiar e colar um prompt (sem rodar comandos)

Abra o Claude Code e cole o conteúdo de [`prompt.md`](./prompt.md). Ele vai gerar o script e configurar o `settings.json` sozinho.

## Opção 2 — Configurar manualmente, só editando arquivos em `~/.claude`

1. Copie o arquivo [`statusline-command.sh`](./statusline-command.sh) para `~/.claude/statusline-command.sh`.
2. Dê permissão de execução ao arquivo (no gerenciador de arquivos, ou marcando "permitir execução como programa" nas propriedades do arquivo).
3. Abra `~/.claude/settings.json` num editor de texto e adicione (ou edite) a chave `"statusLine"` no objeto principal:

   ```json
   {
     "statusLine": {
       "type": "command",
       "command": "bash /home/SEU_USUARIO/.claude/statusline-command.sh"
     }
   }
   ```

   Troque `/home/SEU_USUARIO` pelo caminho real da sua home. Se o arquivo já tiver outras chaves, só adicione `"statusLine"` como mais uma entrada do JSON (não substitua o resto).
4. Salve o arquivo. A nova status line aparece na próxima sessão do Claude Code (ou reabrindo o terminal).

## Requisitos

- `jq` instalado (usado para ler o JSON que o Claude Code envia ao script).
- `git` instalado, se quiser ver o nome da branch.
- Terminal com suporte a cores ANSI e a caracteres UTF-8 (`█`, `░`, emojis).

## Campos que dependem dos dados enviados pelo Claude Code

Alguns campos só aparecem se o Claude Code enviar essa informação no JSON da status line (payload varia por versão/plano):

- `effort`: só aparece se o modelo tiver nível de effort configurado.
- `cost`: só aparece se o campo de custo da sessão estiver presente.
- `branch`: só aparece se o diretório atual for um repositório git.
- `rate_limits` (barra e horário de reset): só aparece para contas que recebem esse dado no payload (pode não existir em todas as contas/planos).

Se um campo não estiver disponível, ele simplesmente não é exibido — nada é inventado.
