---
name: flight-deck
description: Mostra o flight deck do semestre, um painel de texto com notícias do SIGAA, datas importantes (prazos e provas) e barras de falta. Use quando o usuário pedir o flight deck, painel de bordo, dashboard ou visão geral do semestre.
version: 1.4.0
metadata:
  hermes:
    tags: [education, study, sigaa, dashboard]
---

# Flight Deck

O painel é montado pelo script em texto corrido, feito para ler como mensagem normal (inclusive no Telegram, em fonte proporcional). Rode e repasse a saída sem editar:

```
python3 ~/.hermes/study-tracker/scripts/deck.py
```

- **Atualização.** Por padrão, notícias e prazos vêm da base local do SIGAA e as faltas, ao vivo. Se o usuário pedir dados atualizados ("atualiza", "tem notícia nova?"), acrescente `--sync`: leva uns 40 segundos, avise antes de rodar.
- **Envio.** A saída vai como texto da mensagem, **fora** de bloco de código (sem três crases): no Telegram o bloco vira uma caixa separada. Repasse as linhas como estão, sem reescrever, resumir ou reordenar.
- **Acrônimos.** O painel chama cada disciplina pela sigla definida no setup (`Siglas.md`) ou, sem ela, pelas iniciais das palavras relevantes, com romano virando número (Linguagem de Programação II → LP2). Para mudar uma sigla, use `study.py sigla` pela skill `study-setup`. Use sempre os mesmos acrônimos no texto que você escrever junto com o painel, sem o nome por extenso, a não ser que o usuário pergunte o que um acrônimo significa. Acrônimo é só para nome de disciplina: rótulos como Total, Notícias, Datas e Faltas ficam sempre por extenso.
- **Depois do painel**, no máximo duas linhas: a prova mais próxima e a disciplina com menos margem de faltas, com um próximo passo concreto (ex.: "revise a Segunda Avaliação de SBC: 9 dias"). Para detalhar uma prova, use a skill `study-insights`.
- **Integridade das faltas.** Ao consultar frequência diretamente, use `sigaa_get_attendance`, não apenas o campo de faltas no resumo de notas; eles podem divergir. `records: []` com total zero é ausência de registros, não prova de frequência perfeita. Preserve essa ressalva em uma linha após o painel quando aplicável.
- **Erros.** Repasse as linhas finais começando com "SIGAA indisponível" ou "faltas de" e classifique a causa pelo erro: DNS/rede não é falha de credenciais. Se o painel disser "sem dados" ou mostrar `Total: 0/0` após falhas, explique que a consulta não forneceu dados, não que o aluno tenha zero faltas. Sugira `sigaa init` somente se houver necessidade real de reautenticação; para MCP desatualizado, siga o diagnóstico da skill `hermes-agent`.

Responda em português.
