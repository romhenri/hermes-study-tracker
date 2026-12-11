# Mapeamento de avaliações do fim do período

## Coleta

1. Consulte a data local ao vivo; derive o intervalo do levantamento sem reutilizar a data de início da conversa. Inclua avaliações de hoje, pois ainda podem exigir ação.
2. Execute `sigaa_sync` e confirme sucesso antes de chamar a base de atualizada. Liste turmas com `sigaa_list_classes`; cada turma deve aparecer no mapa, mesmo quando não tiver datas válidas.
3. Para cada turma, obtenha `sigaa_get_course_plan(class_code)`. Compare `evaluations` com `schedule`, não apenas uma das tabelas. Busque também `sigaa_list_deadlines` e `sigaa_list_news`.
4. Abra o corpo dos avisos de adiamento, conteúdo, reposição, entrega e apresentação com `sigaa_get_news_body(news_id)`. Abra tarefas com `sigaa_get_tarefa_body(deadline_id)` quando o prazo ou a modalidade exigir detalhe.
5. Para coletas extensas, salve resultados por disciplina em JSON no scratch e agregue por código/ID da turma. Verifique em código o conjunto de turmas cobertas, ordene datas como datas e deduplique as avaliações; descrições parecidas não bastam para identificar duplicatas.

Alternativa já exercitada para planos e agregação: `sigaa plan --class CODIGO --json`, `sigaa deadlines --json` e `sigaa news --json`. Confira `--help` antes de depender de opções. A CLI e o MCP consultam o mesmo domínio, mas um resultado local não prova que o processo MCP foi recarregado.

## Reconciliação

- Dê preferência a um aviso explícito mais recente sobre a mesma avaliação em relação ao plano genérico; registre a divergência, pois o plano pode não ter sido atualizado. Sem evidência suficiente, mantenha o conflito e pergunte ao usuário.
- Preserve a ressalva "a confirmar" do próprio plano. Não transforme a falta de aviso contraditório em confirmação.
- Rejeite como datas operacionais entradas de outro ano letivo ou várias provas com a mesma data-placeholder. Marque a disciplina como sem calendário confiável, nunca como sem provas.
- Não descarte do resultado do serviço algo importante apenas porque um filtro de data foi pedido. Confira localmente as datas recebidas; comparações textuais em DD/MM/AAAA podem trazer registros fora do intervalo.
- Diferencie prazo geral de projeto da apresentação por grupo. Um intervalo com dois dias de apresentação não estabelece o dia do aluno; procure planilha/lista e marque a pendência se ela não estiver acessível.
- Diferencie prova presencial, atividade remota manuscrita, upload e apresentação. Registre horário, formato, identificação exigida e canal de entrega quando explicitados.
- Trate uma lista de matrículas elegíveis à reposição como condição individual: só confirme participação após corresponder à matrícula verificada do usuário. Uma ausência relatada não prova elegibilidade.
- Um deadline encerrado não comprova falta de entrega. Se o estado de submissão não foi consultado, declare-o desconhecido.
- Não trate ausência futura planejada como falta já lançada no SIGAA. Confira conflitos com provas e proponha contato com o professor, sem presumir reposição automática.

## Entrega e persistência

Apresente data de referência, provas/entregas em ordem cronológica, reposições e finais condicionais em seções separadas e uma seção de lacunas por disciplina. Destaque mudanças em relação às datas anteriormente comunicadas. Use siglas consistentes e não invente horários a partir da duração usual da aula.

Se faltarem fontes, entregue um mapa provisório útil e formule apenas as perguntas necessárias para fechá-lo. Não chame o calendário de completo enquanto houver turma sem datas confiáveis.

Após aprovação, cadastre pelo script `study.py exam` usando o mesmo nome de prova para atualização e verifique com `study.py exams`. Confira `study.py map` antes; crie cadastro vazio de uma disciplina real confirmada se necessário, sem inventar ementa. Só grave Google Agenda se solicitado.
