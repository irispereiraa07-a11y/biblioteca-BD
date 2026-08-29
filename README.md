# Base de Dados — Sistema de Gestão de Biblioteca

Projeto da unidade curricular de **Bases de Dados** (2025/26), desenvolvido em grupo (Grupo 48), ao longo de 5 entregas. O trabalho consistiu em modelar, implementar, otimizar e migrar a base de dados de uma biblioteca, terminando com uma aplicação web funcional.

## Estrutura do repositório

O repositório está organizado por entrega, seguindo a evolução do projeto ao longo do semestre:

```
.
├── E1/   Análise de requisitos e modelação conceptual
├── E2/   Esquema relacional, dados e interrogações SQL
├── E3/   Otimização de desempenho (índices e benchmarks)
├── E4/   Migração para MongoDB (modelo NoSQL)
└── E5/   Correções finais + aplicação web (TypeScript/React + PHP)
```

### E1 — Análise de Requisitos
- `Analise_de_Requisitos.pdf` — documento de especificação e levantamento de requisitos
- `diagrama.drawio` — modelo Entidade-Associação (abrir em [draw.io](https://app.diagrams.net))
- `interrogacoes.sql` — primeiras interrogações sobre o modelo

### E2 — Esquema Relacional
- `schema.sql` — definição das tabelas (DDL)
- `data.sql` — dados de povoamento da base de dados
- `queries.sql` — interrogações SQL sobre o esquema
- `procedures.sql` — stored procedures
- `README_E2.md` — notas técnicas desta entrega
- `Relatorio_tecnico.pdf` — relatório técnico

### E3 — Otimização
- `indexes.sql` — índices criados para otimizar as interrogações
- `optimization.sql` — alterações de otimização ao esquema/queries
- `benchmarks.sql` — queries usadas para medir desempenho
- `tempos_*.csv` — tempos de execução antes/depois da otimização
- `Entrega_3.pdf` — relatório com a análise dos resultados

### E4 — Migração para MongoDB
- `modelacao.js` — modelação dos documentos MongoDB
- `queries_mongo_comentadas.js` — interrogações MongoDB comentadas
- `script_export_mongo.sql` / `script_import_mongo.ps1` — scripts de exportação/importação de dados entre SQL e MongoDB
- `relatorio_tecnico.pdf` — relatório técnico da migração

> **Nota:** os ficheiros de dados originais desta entrega (`dados_emprestimo.json`, `dados_recursos.json`, `dados_reserva.json`, `dados_utilizadores.json`, `data_entrega4.sql`) não estão neste repositório por serem volumosos (dezenas de MB cada). Contêm apenas dados de povoamento gerados/importados, não código. Podem ser partilhados à parte se forem necessários para reproduzir o trabalho.

### E5 — Correções finais e aplicação
- `schema.sql`, `procedures_comentadas.sql`, `queries_comentadas.sql`, `optimization_correcao.sql` — versões corrigidas/finais do trabalho relacional
- `diagrama.drawio` — modelo E-A atualizado
- `Entrega_5.pdf` — relatório final
- `ProjTypescript/` — aplicação web do projeto:
  - `App/` — frontend em React + TypeScript (Vite)
  - `api/` — endpoints backend em PHP
  - `DB/` — esquema e scripts da base de dados usados pela aplicação

> **Nota:** `data_corrigido.sql` (dump de dados corrigido, ~19MB) também não está incluído pelo mesmo motivo. O `node_modules/` da aplicação React também foi removido — ver instruções abaixo para o instalar.

## Como correr a aplicação (E5)

```bash
cd E5/ProjTypescript/App
npm install
npm run dev
```

É necessário criar um ficheiro `.env.local` dentro de `App/` com a variável `GEMINI_API_KEY` (usada pelo componente de chat) — ver `App/README.md` para mais detalhes.

## Tecnologias usadas

- SQL (PostgreSQL/MySQL) para o modelo relacional
- MongoDB para o modelo NoSQL
- React + TypeScript (Vite) para o frontend
- PHP para a API backend

## Autores

Grupo 48 — Bases de Dados, 2025/26
