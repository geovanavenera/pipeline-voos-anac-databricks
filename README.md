# Pipeline de voos da ANAC no Databricks

Pipeline de dados com cerca de **1 milhão de voos** (agosto/2025 a julho/2026) para responder: **quais aeroportos, rotas e companhias mais atrasam no Brasil?**

**Tecnologias:** Databricks Free Edition, PySpark, SQL, Delta Lake, Unity Catalog, Lakeflow e Genie.

> Projeto de estudo feito a partir da **Imersão Engenharia de Dados da Alura** (setembro/2026). Usei como referência o [repositório da turma](https://github.com/Alura-Imersao-Engenharia-de-dados-2026/projeto-aviacao-anac), de onde vêm os notebooks, o pipeline de qualidade, a modelagem da Gold e as consultas das perguntas. A VoeBem Analytics é uma empresa fictícia.

## O que fiz além do material

- Executei todo o pipeline no meu próprio ambiente Databricks.
- Acrescentei consultas de conferência para cada tabela da Gold.
- Encontrei **234** aeroportos fora do cadastro da ANAC: os 218 estrangeiros citados no material e mais **16 com código brasileiro**.
- Notei que a LATAM aparece como **duas empresas**, a do Brasil (TAM) e a do Chile, e que o menor cancelamento (0,64%) é da chilena.
- Testei o agente Genie contra consultas SQL, investiguei os erros e ajustei as instruções.

Usei o Claude (IA) como apoio para estudar e revisar o projeto.

## Arquitetura

```mermaid
flowchart LR
    A[CSVs da ANAC] --> B[Bronze<br/>dado bruto]
    B --> C[Silver<br/>tipos e documentação]
    C --> D[Qualidade<br/>quarentena]
    C --> E[Gold<br/>regras de negócio]
    E --> F[Consultas SQL]
    E --> G[Genie]
```

| Camada | O que faz | Voos |
|---|---|---:|
| Bronze | Guarda o dado como veio | 1.014.705 |
| Silver | Converte tipos e documenta, sem apagar linhas | 1.014.705 |
| Gold | Aplica as regras de negócio e remove 41 duplicatas exatas | 1.014.664 |

## Decisões principais

- **A Silver não filtra nada.** Quem decide o que excluir é a Gold.
- **Pontual é até 15 minutos de atraso.** A regra fica na Gold, porque é decisão de negócio e pode mudar.
- **Dado suspeito não é apagado.** O pipeline de qualidade envia os registros para uma quarentena, com o motivo.
- **Atraso absurdo vira nulo.** O voo continua contando, mas não distorce a média.
- **Cancelado não entra no percentual de atraso**, porque não tem horário real de partida.
- **OBT (One Big Table) para consumo.** Junta fato e dimensão, e quem consulta não precisa de join.

## Respostas

| Pergunta | Resposta |
|---|---|
| Aeroportos que mais atrasam | Guarulhos: 27,10% das partidas com mais de 15 min de atraso |
| Rotas domésticas que mais atrasam | Guarulhos - Manaus: 21,26 min em média |
| Atraso ao longo do dia | Menor às 5h (0,92 min) e maior à meia-noite (23,48 min) |
| Companhias | Entre as três grandes brasileiras, a GOL é a mais pontual (86,06%) e a que menos cancela (1,13%) |
| Doméstico x internacional | 5,13 x 19,36 min de atraso médio |
| Recuperação em voo | TAP recupera mais (9,79 min); Campo Grande - Guarulhos perde 4,17 min |

Rankings com volume mínimo: 10.000 voos para companhias, 5.000 para aeroportos e 2.000 para rotas.

**Limites da análise:** a ANAC não informa o motivo do atraso, então os resultados mostram padrões, e não causas.

## Genie

Configurei um agente que responde perguntas em português sobre a tabela `obt_voos`. Sem instruções, ele colocou aeroportos pequenos no topo do ranking. Com as regras de negócio, os números principais passaram a bater com o SQL, mas ainda há falhas, como sugerir causas que o dado não comprova. Detalhes em [`genie/teste_aceitacao.md`](genie/teste_aceitacao.md).

## Estrutura

```text
├── notebooks/            Bronze, Silver e governança
├── pipelines/qualidade/  regras de qualidade e quarentena
├── sql/gold/             dimensão, fato, OBT e conferências
├── sql/perguntas/        respostas das perguntas de negócio
└── genie/                instruções do agente e teste
```

## Como executar

1. Execute `sql/00_preparar_ambiente.sql` para criar o catálogo `voebem`, os schemas e o volume.
2. Baixe os dados no [portal da ANAC](https://sistemas.anac.gov.br/dadosabertos/) ou na pasta `dados/` do repositório da turma.
3. Envie os 12 CSVs de voos para `/Volumes/voebem/bronze/arquivos/vra/` e os 3 cadastros para `/Volumes/voebem/bronze/arquivos/referencias/`.
4. Rode os notebooks `03`, `04` e `05`, nessa ordem.
5. Crie um ETL pipeline (catálogo `voebem`, schema `silver`) com os três arquivos de `pipelines/qualidade/` e execute.
6. Rode `01_dim_aeroporto`, `02_fato_voos` e `03_obt_voos` em `sql/gold/`, conferindo cada etapa com o arquivo `_conferencia`.
7. Rode o notebook `09_governanca_gold`.
8. Consulte `sql/perguntas/`.

## Próximos passos

- Migrar a Gold para dbt, com testes e documentação versionados.
- Agendar a execução e fazer carga incremental dos novos meses.
- Investigar o atraso internacional de Viracopos por tipo de operação (passageiros ou carga).

## Autora

**Geovana Venerá** · estudante de Engenharia de Software · [GitHub](https://github.com/geovanavenera)

Fonte dos dados: ANAC, Voo Regular Ativo (VRA).
