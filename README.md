# Projeto Final 3ª VA: Pipeline de Dados, da Limpeza à História
## Grupo 4 · Mobilidade: acidentes nas rodovias federais (PRF)

Data Science · Engenharia de Software · UniEVANGÉLICA

## Tema e pergunta-guia
**Tema:** acidentes nas rodovias federais brasileiras registrados pela Polícia Rodoviária Federal (PRF).

**Pergunta-guia:** onde morrem mais pessoas por acidente, considerando população e frota? Horário e clima pesam?

## Integrantes
- Felipe Rodrigues Sousa - 2310179
- Ian Correa Couto - 2310137
- Deusmair Junio Souza Prado - 2310074
- [Nome completo 4]
- [Nome completo 5]

## Fontes de dados

| # | Fonte | Publicador | Link | Data da coleta | Formato | Uso no projeto |
|---|---|---|---|---|---|---|
| 1 | **Principal:** Acidentes 2026, agrupados por ocorrência (`datatran2026.csv`) | Polícia Rodoviária Federal (PRF) | https://www.gov.br/prf/pt-br/acesso-a-informacao/dados-abertos/dados-abertos-da-prf | 07/10/2026 | CSV (`;`, latin-1) | Base do trabalho de limpeza |
| 2 | Acidentes 2025, agrupados por ocorrência (`datatran2025.csv`) | Polícia Rodoviária Federal (PRF) | https://www.gov.br/prf/pt-br/acesso-a-informacao/dados-abertos/dados-abertos-da-prf | 02/12/2026 | CSV (`;`, latin-1) | `concat` com 2026 |
| 3 | Estimativas da População 2025 por município (`POP2025_20260113.xls`) | IBGE | https://ftp.ibge.gov.br/Estimativas_de_Populacao/Estimativas_2025/POP2025_20260113.xls (página: https://www.ibge.gov.br/estatisticas/sociais/populacao/9103-estimativas-de-populacao.html) | 02/12/2026 | Excel (.xls) | `merge` por município + UF |
| 4 | Frota de veículos por município e tipo, dez/2025 (`FrotaporMunicipioetipoDEZEMBRO2025.xlsx`) | Senatran (Ministério dos Transportes) | https://www.gov.br/transportes/pt-br/assuntos/transito/conteudo-Senatran | 06/12/2026 | Excel (.xlsx) | `merge` inner + `join` por `cod_ibge` |

As fontes 2, 3 e 4 são as sugeridas para o Grupo 4 no enunciado do projeto. O IBGE e a Senatran são publicadores diferentes da fonte principal.

## Estrutura do repositório
```
projeto-grupo04/
├── README.md
├── requirements.txt
├── dados/
│   ├── brutos/        # arquivos originais
│   ├── tratados/      # CSVs após limpeza e integração (gerados pelo notebook 01)
│   └── projeto.db     # banco SQLite (gerado pelo notebook 02)
├── notebooks/
│   ├── 01_extracao_integracao.ipynb
│   ├── 02_etl_sql.ipynb
│   └── 03_eda_visualizacao.ipynb
├── sql/consultas.sql
├── figuras/           # gráficos exportados em PNG (notebook 03)
└── docs/
```

## Como rodar
1. Instale as dependências: `pip install -r requirements.txt`
2. Confira se os 4 arquivos estão em `dados/brutos/`: `datatran2026.csv`, `datatran2025.csv`, `POP2025_20260113.xls` e `FrotaporMunicipioetipoDEZEMBRO2025.xlsx` (links na tabela acima).
3. Abra `notebooks/01_extracao_integracao.ipynb` e use **Kernel → Restart & Run All**. Ele grava as tabelas tratadas em `dados/tratados/` (a tabela de acidentes sai compactada como `.csv.gz`; o pandas lê direto com `pd.read_csv`).
4. Abra `notebooks/02_etl_sql.ipynb` e use **Kernel → Restart & Run All**. Ele carrega as tabelas tratadas no banco `dados/projeto.db` e roda as consultas de `sql/consultas.sql`, incluindo a view `vw_resumo_municipio`.
5. Abra `notebooks/03_eda_visualizacao.ipynb` e use **Kernel → Restart & Run All**. Ele responde as 5 perguntas analíticas e exporta os gráficos para `figuras/`.

## Perguntas, hipóteses e status (CP3)
| # | Pergunta | Status da hipótese |
|---|---|---|
| 1 | Horário pesa? | Confirmada — madrugada é 2,4x mais letal que a manhã |
| 2 | Clima pesa? | Refutada — neblina (não chuva) é a condição mais letal |
| 3 | Onde morrem mais por habitante? | Confirmada — TO, RO e PI lideram, não as UFs mais populosas |
| 4 | Frota pesa? | Refutada — correlação ≈ 0 entre frota per capita e mortes per capita |
| 5 | Sazonalidade (dezembro)? | Refutada/inconclusiva — agosto é o mês mais letal, variação pequena |

Detalhes, números e os gráficos de cada pergunta estão em `notebooks/03_eda_visualizacao.ipynb`.

## Vídeo do pitch
*(entrega final)*
