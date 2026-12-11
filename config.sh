#!/bin/sh
# Aplica no Hermes as configurações que o Study Tracker usa (lista e motivos em CONFIG.md).
# Idempotente: rodar de novo atualiza o que já existe, sem duplicar.
set -e
command -v hermes >/dev/null || { echo "hermes não está no PATH (rode o install.sh do Hermes antes)"; exit 1; }

# 1. Mensagens de agendamento chegam só com o conteúdo, sem "Cronjob Response" nem rodapé.
hermes config set cron.wrap_response false >/dev/null
echo "cron.wrap_response = false"

# Conversa no Telegram sem mensagens de sistema: mensagem nova durante uma resposta entra na
# mesma resposta (steer) em vez de interromper, sem aviso de "Interrupting" nem "⏳ Working".
hermes config set display.busy_input_mode steer >/dev/null
hermes config set display.busy_steer_ack_enabled false >/dev/null
hermes config set display.long_running_notifications off >/dev/null
env=$HOME/.hermes/.env
grep -q '^HERMES_GATEWAY_BUSY_ACK_ENABLED=' "$env" 2>/dev/null || echo 'HERMES_GATEWAY_BUSY_ACK_ENABLED=false' >> "$env"
echo "display: busy_input_mode = steer, busy acks e long_running_notifications desligados"

# Falha de agendamento (Mac dormindo, provedor fora) nunca vira mensagem no Telegram: o aviso
# "⚠️ Cron ... failed" é suprimido e o run continua registrado em hermes cron incidents.
hermes config set display.suppress_warning_notifications true >/dev/null
echo "display.suppress_warning_notifications = true"

# Mac na tomada não dorme sozinho, para os agendamentos acharem rede. Na bateria segue dormindo.
if [ "$(uname)" = Darwin ] && [ "$(pmset -g custom | awk '/AC Power/{a=1} a && $1=="sleep"{print $2; exit}')" != 0 ]; then
    sudo pmset -c sleep 0
fi
echo "pmset -c sleep = 0"

# Agenda: o Google Calendar entra pelas tools notion-calendar-* do MCP notion. A skill embutida
# google-workspace pede um client_secret do Google Cloud e roubava os pedidos de agenda.
hermes config set skills.disabled '["google-workspace"]' --force >/dev/null
echo "skills.disabled = [google-workspace]"

# Cria ou atualiza um agendamento pelo nome. Este arquivo é a fonte do texto: se o job já
# existe, o texto e o horário são sobrescritos com os daqui.
# Uso: job <nome> <cron> <prompt> [flags extras do create]
job() {
    name=$1 schedule=$2 prompt=$3
    shift 3
    id=$(hermes cron list 2>/dev/null | awk -v n="$name" '
        /^  [0-9a-f]+ \[/ { id = $1 }
        $1 == "Name:" { sub(/^ *Name: */, ""); if ($0 == n) print id }' | head -1)
    if [ -n "$id" ]; then
        hermes cron edit "$id" --schedule "$schedule" --prompt "$prompt" >/dev/null
        echo "cron: '$name' atualizado ($id)"
    else
        hermes cron create "$schedule" "$prompt" --name "$name" "$@" \
            --deliver telegram --timezone America/Sao_Paulo --catch-up off >/dev/null
        echo "cron: '$name' criado"
    fi
}

# 2. Check-in de estudos às 19h nos dias úteis, no Telegram.
job "Check-in de estudos 19h" "0 19 * * 1-5" "Check-in diário de estudos pelo Telegram. Rode o exams e o review do Study Tracker para todas as disciplinas e escreva uma mensagem curta em português. (1) Se houver prova marcada como URGENTE (até 21 dias), comece por ela: disciplina, dias restantes, assuntos pendentes e o ritmo por dia; proponha priorizar essa disciplina hoje e pergunte se eu topo (com duas provas urgentes, pergunte qual priorizar). (2) Até 3 assuntos para revisar, cada um com o motivo em poucas palavras (prova chegando, acerto baixo, dias sem estudar, erro recorrente). (3) Termine perguntando o que eu estudei hoje e quantos exercícios acertei, para eu responder e registrar. Se ainda não houver disciplinas ou histórico, diga isso em uma linha e sugira colar a ementa de uma disciplina. Sem tabelas, no máximo 8 linhas." \
    --skill study-insights

# 3. Compromissos do dia às 7h, 12h e 18h, lidos do Google Calendar pelo MCP notion.
job "Compromissos do dia" "0 7,12,18 * * *" "Lembrete de compromissos pelo Telegram. Este lembrete roda às 7h, 12h e 18h (fuso America/Sao_Paulo); escolha a janela pela hora atual: às 7h, todos os eventos de hoje (00:00 a 23:59), incluindo os de dia inteiro; às 12h, de agora até 18:00; às 18h, de agora até 23:59. Fora desses horários (rodada manual), use a janela do horário anterior mais próximo. Eventos de dia inteiro só entram no das 7h. Use notion-calendar-list-events para listar os eventos da janela nos meus calendários: o principal da conta Google, Família e os de disciplina (ex.: SBC - 2026.2), mesmo os somente leitura. Ignore calendários compartilhados por outras pessoas (os que têm nome de e-mail, exceto o principal), blocos 'Busy', feriados e eventos recusados. Só leia, nunca crie nem altere eventos. Escreva em português, sem tabela nem bloco de código: com 2 ou mais eventos, um bullet por evento começando com o caractere '•' (não use '-', o Telegram mostra o traço cru); com um só, uma linha sem bullet. Em ordem, no formato '**HH:MM** · título · local': negrito só no horário (dia inteiro vira '**Dia todo**'), local só se houver, mantendo o link que vier no local do evento (ex.: Luma, Meet); título sem link, nunca o link do Notion Calendar. Comece com a linha 'Compromissos de hoje:' às 7h ou 'Próximos compromissos:' nos outros (sem negrito), seguida de uma linha em branco. Se não houver nenhum evento na janela, responda exatamente [SILENT]. Se a tool falhar por login, diga em uma linha para rodar hermes mcp login notion no terminal."
