# Configuração do Hermes

O Study Tracker depende de configurações que vivem em `~/.hermes`, fora deste repositório. Esta página lista todas, quem aplica cada uma e por quê.

## Ordem num Mac novo

1. Instalar o [Hermes Agent](https://github.com/NousResearch/hermes-agent) e escolher o modelo: `hermes setup`.
2. `./install.sh`: liga o vault e as skills, instala o sigaa-tools e registra o MCP `sigaa`.
3. `sigaa init`: salva o login do SIGAA no keychain.
4. `hermes gateway setup`, escolhendo Telegram, e `hermes gateway install`: liga o bot.
5. `./config.sh`: aplica as configurações do Hermes abaixo.

Rodar `install.sh` ou `config.sh` de novo é seguro: os dois atualizam o que já existe, sem duplicar.

## Aplicadas pelo `config.sh`

| Configuração | Valor | Por quê |
|---|---|---|
| `cron.wrap_response` | `false` | Mensagens de agendamento chegam no Telegram só com o conteúdo, sem o cabeçalho "Cronjob Response: …" e o rodapé "To stop or manage this job…". Vale para todos os agendamentos do Hermes. |
| `skills.disabled` | `[google-workspace]` | A agenda passa pelo MCP `notion` (ver [CONNECTIONS.md](CONNECTIONS.md)). A skill embutida `google-workspace` pegava os pedidos de agenda e pedia um arquivo `client_secret` do Google Cloud. |
| `display.busy_input_mode` | `steer` | Mandar uma segunda mensagem enquanto o Hermes responde (ex.: "no contexto de IA") acrescenta à resposta em andamento. O padrão `interrupt` cancelava a primeira e respondia "⚠️ Your message was interrupted… Please send it again". |
| `display.busy_steer_ack_enabled` e `HERMES_GATEWAY_BUSY_ACK_ENABLED` (em `~/.hermes/.env`) | `false` | Sem o aviso "⚡ Interrupting current task" ou "Queued" quando chega mensagem com o Hermes ocupado. |
| `display.long_running_notifications` | `off` | Sem o "⏳ Working — 5 min — …" a cada 3 minutos de resposta longa. |
| `display.suppress_warning_notifications` | `true` | Falha de agendamento (Mac dormindo sem rede, provedor do modelo fora) não manda o "⚠️ Cron … failed" nem o "♻️ Recovered reply" com ele no Telegram, e avisos de erro do motor somem da conversa. O resultado normal dos agendamentos e as respostas continuam. As falhas ficam em `hermes cron incidents`. |
| `pmset -c sleep` (macOS) | `0` | Na tomada o Mac não dorme sozinho e os agendamentos rodam com rede. Na bateria ou com a tampa fechada ele ainda dorme, e o lembrete daquele horário não sai. Pede `sudo` só se ainda não estiver aplicado. |
| Agendamento "Check-in de estudos 19h" | `0 19 * * 1-5`, fuso `America/Sao_Paulo`, skill `study-insights`, entrega `telegram`, `--catch-up off` | Check-in nos dias úteis: prova urgente primeiro (pedindo prioridade), até 3 revisões com o motivo e a pergunta "o que você estudou hoje?". Com o Mac desligado às 19h, o dia é pulado, para não chegar atrasado. |
| Agendamento "Compromissos do dia" | `0 7,12,18 * * *`, fuso `America/Sao_Paulo`, entrega `telegram`, `--catch-up off` | Às 7h, todos os eventos do dia; às 12h, os que vão até as 18h; às 18h, os que faltam até o fim do dia. Cada lembrete cobre só a janela até o próximo, lidos do Google Calendar pelo MCP `notion` (somente leitura). Sem evento restante, o agente responde `[SILENT]` e nada chega. |

O texto dos agendamentos está no próprio `config.sh`, que é a fonte dele: edite lá e rode o script de novo. Uma edição feita com `hermes cron edit` é sobrescrita na próxima execução.

## Aplicadas pelo `install.sh`

| Configuração | Onde | Por quê |
|---|---|---|
| Link do vault | `~/.hermes/study-tracker` → este repo | As skills chamam `~/.hermes/study-tracker/scripts/study.py` de qualquer pasta. |
| `skills.external_dirs` | `[~/.hermes/study-tracker/skills]` em `~/.hermes/config.yaml` | O Hermes descobre as skills do repo; editar o repo já atualiza o Hermes. Antes eram symlinks em `skills/education/`, mas o Hermes não acha skill em pasta-symlink na hora de editar, e as melhorias que ele mesmo aprende se perdiam. |
| MCP `sigaa` | `mcp_servers` em `~/.hermes/config.yaml`, `connect_timeout` 60, todas as tools | O servidor leva uns 7 segundos para subir; com o tempo padrão de 30 segundos, a conexão falhava às vezes. |

## Manuais (pessoais ou secretas, nunca no repo)

| Configuração | Onde | Como |
|---|---|---|
| Modelo | `model.provider` e `model.default` em `~/.hermes/config.yaml` | `hermes model`. Qualquer provedor funciona; aqui é `openai-codex`, com login da conta ChatGPT/Codex. |
| Token do bot | `TELEGRAM_BOT_TOKEN` em `~/.hermes/.env` | Criado no @BotFather; `hermes gateway setup` grava. |
| Quem pode falar com o bot | `TELEGRAM_ALLOWED_USERS` em `~/.hermes/.env` | Só o seu ID do Telegram. O bot tem acesso ao terminal do Mac, então nunca deixe vazio. |
| Login do SIGAA | Keychain do macOS | `sigaa init` (ou `sigaa login` depois de trocar a senha). |
