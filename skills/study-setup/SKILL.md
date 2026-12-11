---
name: study-setup
description: Configura o semestre no Study Tracker. Use quando o usuário quiser cadastrar as disciplinas do semestre, importar disciplinas ou provas do SIGAA, definir siglas, informar ou mudar datas de prova, dizer o que já estudou antes de começar, ou quando outra skill do Study Tracker disser que a disciplina não está cadastrada.
version: 1.4.0
metadata:
  hermes:
    tags: [education, study, setup]
---

# Study Setup

Cada disciplina vira uma nota `Disciplinas/<Nome>.md` no vault do Obsidian do usuário. Grave sempre pelo script:

```
S="python3 ~/.hermes/study-tracker/scripts/study.py"
```

**SIGAA.** Quando as ferramentas `sigaa_*` do MCP `sigaa` estiverem disponíveis, busque disciplinas, planos e datas por elas antes de perguntar ao usuário. Use somente operações de leitura e sincronização neste fluxo; não presuma que todas as ferramentas disponíveis sejam de leitura. Se houver falha de autenticação, diferencie-a de problemas de rede e da versão instalada; para atualização do MCP, siga `hermes-agent` em vez de solicitar novas credenciais automaticamente. Nunca peça senha no chat.

**Dados reais e demonstração.** Não substitua silenciosamente uma disciplina ausente por um cadastro com rótulo demo/teste. Identifique a natureza do cadastro e obtenha confirmação antes de gravar estudos reais nele.

## Passos

1. **Disciplinas.** Rode `$S map` para ver as que já existem e evitar duplicar.
   - Com SIGAA: `sigaa_list_classes` traz as turmas matriculadas (código e nome em maiúsculas). Proponha os nomes em grafia normal, com acento ("CALCULO NUMERICO" → "Cálculo Numérico"), e confirme a lista com o usuário.
   - Sem SIGAA: pergunte as disciplinas do semestre.
   - Siglas: o flight deck e as respostas chamam cada disciplina por sigla, por padrão as iniciais (Linguagem de Programação II → LP2). Mostre as siglas propostas e pergunte se alguma deve ser diferente; grave só as que o usuário mudar: `$S sigla "Cálculo Numérico" NUM`. Repetir o comando troca a sigla.
2. **Assuntos.** Para cada disciplina, consiga a lista de assuntos e siga a skill `to-topics`, que organiza e grava a nota.
   - Com SIGAA: `sigaa_get_course_plan(class_code)` traz o plano de curso, cujo `schedule` descreve cada aula. Quando as descrições forem conteúdo ("Integração numérica: trapézio"), use-as como a lista bruta da `to-topics`; se forem genéricas ("Aula 1"), trate como plano vazio.
   - Sem SIGAA, ou plano vazio: peça a ementa ao usuário. Se ele não tiver, crie a nota vazia com `$S setup "Cálculo I"`; os assuntos entram depois pela `to-topics`.
3. **Provas.** Grave uma prova por vez em `Datas/Provas.md`:
   `$S exam "Cálculo I" 2026-12-02 --name P1 --topics "Limites,Derivadas"`
   - Com SIGAA: sincronize a base antes de um levantamento completo; consulte as turmas, os planos ao vivo, os prazos e os avisos relevantes. Reconcilie `evaluations`, `schedule`, deadlines e o texto integral dos avisos; não use apenas os títulos. Inclua hoje e as datas futuras, com ano explícito. Para o procedimento de auditoria e os critérios de precedência, siga `references/exam-mapping.md`.
   - Separe provas regulares, trabalhos/apresentações, reposições e exames finais. No mapa, reposições/finais são condicionais e não significam que o aluno deve realizá-las. Cadastre essas categorias somente quando o usuário quiser; mostre conflitos e itens "a confirmar" antes da importação. Um pedido de mapear não autoriza criar eventos na agenda nem importar datas incertas.
   - Sem SIGAA: pergunte as datas.
   - Pergunte quais assuntos caem em cada prova. Sem `--topics`, a prova cobre a ementa inteira; um assunto pai cobre seus subassuntos. Repetir o comando com o mesmo `--name` atualiza a prova (data adiada, assuntos novos).
4. **Ponto de partida.** Pergunte o que ele já tinha estudado antes de usar o tracker e marque: `$S status "Cálculo I" "Limites" done` (`doing` para o que está em andamento).
5. **Fim.** Rode `$S map` e `$S exams` e mostre o resultado.

Completo quando toda disciplina confirmada tem nota, cada uma tem os assuntos aprovados ou o combinado de que eles virão depois, e as provas confirmadas estão em `$S exams`.

Datas e assuntos de prova podem chegar a qualquer momento do semestre ("a P2 de Física é dia 10, cai dinâmica", "puxa as provas novas do SIGAA"): rode só o passo 3.

Responda em português.
