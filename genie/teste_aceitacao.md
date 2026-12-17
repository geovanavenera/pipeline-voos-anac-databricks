# Teste do Genie

**Critério:** o agente devolve os mesmos números das consultas em `sql/perguntas/`?

**Como testei:** fiz as perguntas das duas primeiras linhas antes de escrever as instruções e repeti depois. As demais foram testadas só com instruções. Cada resposta foi comparada com a consulta de referência.

| Pergunta | Sem instruções | Com instruções |
|---|---|---|
| P1 e P1b: aeroportos e rotas | ❌ Patos de Minas e Manaus - Apuí em 1º, por falta de volume mínimo | ⚠️ Rotas corretas; em aeroportos, falta Campo Grande |
| P3: companhias | ⚠️ Usou só voos domésticos (GOL com 87,1%) | ✅ GOL com 86,06% e 1,13% |
| P2: atraso por hora | Não testada | ✅ Picos corretos, depois de um ajuste |
| P4 e P4b: doméstico x internacional | Não testada | ✅ 5,13 x 19,36 min |
| P5 e P5b: recuperação em voo | Não testada | ⚠️ Números corretos, mas com causas inventadas |

## Erros que investiguei

### 1. Rota com 50 minutos de atraso
O agente respondeu 50,1 min para Manaus - Guarulhos; minha consulta dava 15,67. A hipótese era que ele calculava a média só com os voos atrasados. Testei em `sql/perguntas/genie_investigacao_atraso_medio.sql` e deu 50,06. As duas contas são válidas, mas respondem perguntas diferentes. Defini a média padrão nas instruções e o ranking passou a bater.

### 2. Campo Grande fora da lista
Com 5.007 voos, Campo Grande deveria ser o 6º aeroporto (15,74%). No SQL gerado havia `partida_pontual IS NOT NULL` no `WHERE`, que tira os cancelados **antes** da contagem. Assim, o aeroporto fica abaixo do corte de 5.000. O agente manteve o filtro mesmo com a regra escrita e com o SQL de exemplo.

### 3. Pico de atraso no horário errado
O agente apontou 23h como pico do dia e ignorou a madrugada. Por percentual, o pico é mesmo 23h (25,97%); por atraso médio, é a meia-noite (23,48 min). Pedi as 24 horas e as duas medidas, e ele passou a mostrar os dois picos.

## Limitações conhecidas

- Grupos no limite do volume mínimo podem sumir dos rankings.
- Na P2, o texto não descreve o período de 1h às 4h.
- Na P5, o agente sugeriu causas que o dado não comprova, mesmo com a regra proibindo.
- Aeroportos estrangeiros aparecem só com o código nas rotas (SABE, SKBO).
- A resposta pode variar entre execuções, e não repeti cada pergunta várias vezes.

**Conclusão:** as instruções reduzem os erros, mas não garantem a resposta. Uso o agente para explorar e confiro os números com SQL antes de qualquer decisão.
