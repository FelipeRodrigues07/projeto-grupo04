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
| 4 | *(CP2)* Frota de veículos por município | Senatran (Ministério dos Transportes) | https://www.gov.br/transportes/pt-br/assuntos/transito/conteudo-Senatran | — | Excel | `merge`/`join` por município + UF |

As fontes 2, 3 e 4 são as sugeridas para o Grupo 4 no enunciado do projeto. O IBGE e a Senatran são publicadores diferentes da fonte principal.

## Estrutura do repositório
```
projeto-grupo04/
├── README.md
├── requirements.txt
├── dados/
│   ├── brutos/        # arquivos originais
│   ├── tratados/      # CSVs após limpeza e integração (gerados pelo notebook 01)
│   └── projeto.db     # (CP2)
├── notebooks/
│   ├── 01_extracao_integracao.ipynb
│   ├── 02_etl_sql.ipynb          # (CP2)
│   └── 03_eda_visualizacao.ipynb # (CP3)
├── sql/consultas.sql             # (CP2)
├── figuras/
└── docs/
```

## Como rodar
1. Instale as dependências: `pip install -r requirements.txt`
2. Confira se os 3 arquivos estão em `dados/brutos/`: `datatran2026.csv`, `datatran2025.csv` e `POP2025_20260113.xls` (links na tabela acima).
3. Abra `notebooks/01_extracao_integracao.ipynb` e use **Kernel → Restart & Run All**.
4. O notebook grava as tabelas tratadas em `dados/tratados/` (a tabela integrada sai compactada como `.csv.gz`; o pandas lê direto com `pd.read_csv`).

## Vídeo do pitch
*(entrega final)*
