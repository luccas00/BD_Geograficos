# Base Geográfica Sintética de Acessibilidade a Serviços de Saúde

Trabalho da disciplina **CSI803 – Banco de Dados Geográficos (UFOP/ICEA)**.

## Integrantes

- **Luccas Carneiro** — Matrícula **20.1.8015**
- **Thiago Ker** — Matrícula **23.2.8019**

## Descrição

**Versão da base: 1.0.0.**

Base geográfica sintética para análises de acessibilidade a serviços de saúde em um recorte urbano inspirado espacialmente em João Monlevade/MG. Não representa estabelecimentos, bairros ou vias reais. O objetivo é demonstrar preparação, modelagem, carga, validação e documentação de dados espaciais no PostGIS de forma totalmente reprodutível.

A base possui **630 feições**:

| Tabela | Geometria | Registros | Finalidade |
|---|---|---:|---|
| `bairro` | `POLYGON` | 30 | Divisões territoriais sintéticas |
| `unidade_saude` | `POINT` | 300 | Localizações sintéticas de serviços de saúde |
| `via_acesso` | `LINESTRING` | 300 | Vias sintéticas para análise de acessibilidade |

## Fonte e licença

Os dados são **100% sintéticos**, gerados pelo script `scripts/gerar_dados.py` com semente fixa `8032026`. Não há URL, órgão ou conjunto externo de origem e não são utilizados dados pessoais nem dados brutos de terceiros.

- Dados sintéticos: CC0 1.0 (ver `LICENSE`).
- Scripts e documentação: MIT (ver `LICENSE`).

## Sistema de referência

**EPSG:31983 — SIRGAS 2000 / UTM zone 23S**. Foi escolhido porque o recorte está em Minas Gerais e o sistema projetado usa metros, facilitando consultas de distância, comprimento e proximidade sem conversões adicionais.

## Requisitos

### Forma recomendada

- Docker + Docker Compose
- Imagem `postgis/postgis:16-3.4` (PostgreSQL 16 + PostGIS 3.4)

### Instalação local equivalente

- PostgreSQL 16 ou superior
- PostGIS 3.4 ou superior
- Python 3.10+ apenas se desejar regenerar os dados (sem bibliotecas externas)

## Importação em banco limpo

### Opção A — Docker (recomendada)

Linux/macOS:

```bash
./scripts/testar_postgis.sh
```

Windows PowerShell:

```powershell
./scripts/testar_postgis.ps1
```

Os scripts sobem um banco limpo, criam as tabelas, carregam os 630 registros e executam as verificações.

### Opção B — PostgreSQL/PostGIS já instalado

```bash
createdb bd_geografica
psql -d bd_geografica -f sql/schema.sql
psql -d bd_geografica -f sql/dados.sql
psql -d bd_geografica -f sql/verificacao.sql
```

## Regeneração dos dados

```bash
python scripts/gerar_dados.py
python scripts/validar_geracao.py
```

A mesma semente produz a mesma estrutura e os mesmos registros.

## Estrutura

```text
base_geografica_saude_joao_monlevade/
├── README.md
├── DICIONARIO.md
├── LICENSE
├── docker-compose.yml
├── sql/
│   ├── schema.sql
│   ├── dados.sql
│   ├── consultas.sql
│   └── verificacao.sql
├── dados/
│   ├── brutos/README.md
│   └── tratados/
│       ├── bairro.geojson
│       ├── unidade_saude.geojson
│       └── via_acesso.geojson
├── scripts/
│   ├── gerar_dados.py
│   ├── validar_geracao.py
│   ├── testar_postgis.sh
│   └── testar_postgis.ps1
└── docs/
    ├── der.png
    ├── der.mmd
    └── relatorio.tex
```

## Relacionamentos

- `unidade_saude.bairro_id → bairro.id_bairro` (`N:1`).
- `via_acesso.bairro_id → bairro.id_bairro` (`N:1`).
- Integridade espacial adicional: `ST_CoveredBy(unidade_saude.geom, bairro.geom)`.
- Integridade espacial adicional: `ST_CoveredBy(via_acesso.geom, bairro.geom)`.

As duas regras espaciais são aplicadas por triggers no momento de inserção/alteração.

## Consultas espaciais

`sql/consultas.sql` contém exemplos com:

- `ST_CoveredBy` para validação espacial;
- `ST_DWithin` para proximidade;
- KNN (`<->`) para localizar a via mais próxima;
- `ST_Distance` para distância em metros;
- `ST_Length` para extensão das vias.

## Dicionário

Toda a documentação da base, atributos, domínios, relacionamentos, qualidade, limitações e exemplos está no arquivo [`DICIONARIO.md`](DICIONARIO.md).

## Como citar

> CARNEIRO, Luccas Vinicius Prudencio Aliani Santos; PREENCHER SEGUNDO INTEGRANTE. Base Geográfica Sintética de Acessibilidade a Serviços de Saúde. Trabalho da disciplina CSI803 — Banco de Dados Geográficos, UFOP, 2026.


## Validação final antes da entrega

Execute o teste em um banco PostGIS limpo antes do envio:

Linux/macOS:
```bash
./scripts/testar_postgis.sh
```

Windows PowerShell:
```powershell
.\scripts\testar_postgis.ps1
```

A entrega só deve ser considerada final depois que o teste terminar sem erros e o repositório estiver publicado como **público** no GitHub.
