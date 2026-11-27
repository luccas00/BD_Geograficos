# Dicionário de Dados

## 1. Visão geral

| Item | Descrição |
|---|---|
| **Título** | Base Geográfica Sintética de Acessibilidade a Serviços de Saúde |
| **Finalidade** | Apoiar exercícios de análise espacial de oferta e acessibilidade a serviços de saúde em ambiente PostGIS. |
| **Fonte** | Dados sintéticos gerados por `scripts/gerar_dados.py`; não há órgão, URL ou base externa de origem. |
| **Método de geração** | Grade de 30 polígonos de 1 km²; pontos e linhas gerados dentro de cada polígono. Processo determinístico documentado na seção 1.1. |
| **Versão da base** | `1.0.0` |
| **Semente** | `8032026` |
| **Data de geração da entrega** | 02/11/2026 |
| **Licença** | Dados: CC0 1.0; scripts/documentação: MIT. |
| **Cobertura espacial** | Recorte sintético de aproximadamente 5 km × 6 km, posicionado em UTM 23S próximo a João Monlevade/MG. |
| **Cobertura temporal** | Retrato sintético; `data_implantacao` varia entre 2000 e 2026. Não representa série histórica real. |
| **SRID** | EPSG:31983 — SIRGAS 2000 / UTM zone 23S. |
| **Justificativa do SRID** | Sistema projetado apropriado ao recorte em MG e com unidade métrica, adequado para distâncias e comprimentos. |
| **Precisão** | Coordenadas sintéticas armazenadas com milésimos de metro no SQL; não expressam precisão de levantamento real. |
| **Tratamentos** | Padronização `snake_case`, UTF-8, tipagem geométrica, validação de geometria, restrições de domínio, integridade referencial, integridade espacial e índices GiST. Os dados já são gerados diretamente em EPSG:31983, portanto não há reprojeção. Como a validação encontrou 0 geometrias inválidas, `ST_MakeValid` não foi necessário. |


### 1.1 Parâmetros e distribuições da geração sintética

| Parâmetro | Valor/regra |
|---|---|
| Script | `scripts/gerar_dados.py` |
| Versão da base | `1.0.0` |
| Semente aleatória | `8032026` |
| SRID de geração | `EPSG:31983` |
| Origem da grade | E=688770 m; N=7805289 m |
| Grade territorial | 5 colunas × 6 linhas |
| Tamanho da célula | 1.000 m × 1.000 m |
| Bairros | 30 polígonos |
| Unidades por bairro | 10 pontos, totalizando 300 |
| Vias por bairro | 10 linhas, totalizando 300 |
| Posição das unidades | Distribuição uniforme, com margem mínima de 80 m da borda |
| População por bairro | Inteiro pseudoaleatório uniforme entre 3.500 e 15.000 |
| Renda média | Real pseudoaleatório uniforme entre R$ 1.600 e R$ 6.200 |
| Tipo de unidade | Ciclo entre `ubs`, `upa`, `hospital` e `clinica_publica` |
| Capacidade diária | Valor-base por tipo + variação inteira pseudoaleatória de -20 a +60 |
| Data de implantação | Ano 2000–2026, mês 1–12 e dia 1–28 |
| Vias | Cinco horizontais e cinco verticais por bairro, internas ao polígono |
| Categoria viária | Ciclo entre `local`, `coletora` e `arterial` |
| Velocidade | 30, 50 ou 60 km/h conforme a categoria |
| Sentido | Alternância determinística entre `unico` e `duplo` |

Com a mesma semente, `sql/dados.sql` e os GeoJSON tratados são reproduzidos de forma idêntica.

## 2. Tabela `bairro`

Divisões territoriais sintéticas. **Geometria:** `Polygon` · **SRID:** 31983 · **Registros:** 30.

| Coluna | Tipo | Tamanho/Domínio | Nulo? | PK/FK | Descrição | Exemplo |
|---|---|---|---|---|---|---|
| `id_bairro` | integer | > 0 | Não | PK | Identificador do bairro. | `1` |
| `nome` | varchar | 80, único | Não | — | Nome sintético. | `Bairro Sintetico 01` |
| `zona` | varchar | norte/sul/leste/oeste/central | Não | — | Zona urbana sintética. | `norte` |
| `populacao` | integer | >= 0 | Não | — | População sintética. | `14942` |
| `renda_media` | numeric | (10,2), >= 0 | Não | — | Renda média sintética em reais. | `6116.03` |
| `area_km2` | numeric | (10,3), > 0 | Não | — | Área aproximada. | `1.000` |
| `densidade_hab_km2` | numeric | (12,2), >= 0 | Não | — | Densidade populacional. | `14942.00` |
| `geom` | geometry | Polygon, 31983 | Não | — | Limite territorial. | `(geometria)` |

## 3. Tabela `unidade_saude`

Serviços de saúde sintéticos. **Geometria:** `Point` · **SRID:** 31983 · **Registros:** 300.

| Coluna | Tipo | Tamanho/Domínio | Nulo? | PK/FK | Descrição | Exemplo |
|---|---|---|---|---|---|---|
| `id_unidade` | integer | > 0 | Não | PK | Identificador da unidade. | `1` |
| `bairro_id` | integer | bairro existente | Não | FK | Bairro da unidade. | `1` |
| `nome` | varchar | 120, único | Não | — | Nome sintético. | `Unidade de Saude 001` |
| `tipo` | varchar | ubs/upa/hospital/clinica_publica | Não | — | Categoria do serviço. | `hospital` |
| `capacidade_diaria` | integer | > 0 | Não | — | Capacidade sintética de atendimentos/dia. | `587` |
| `atendimento_24h` | boolean | true/false | Não | — | Indica operação 24 horas. | `true` |
| `data_implantacao` | date | AAAA-MM-DD | Não | — | Data sintética de implantação. | `2011-08-10` |
| `geom` | geometry | Point, 31983 | Não | — | Localização pontual da unidade. | `(geometria)` |

## 4. Tabela `via_acesso`

Vias sintéticas utilizadas para análises de proximidade. **Geometria:** `LineString` · **SRID:** 31983 · **Registros:** 300.

| Coluna | Tipo | Tamanho/Domínio | Nulo? | PK/FK | Descrição | Exemplo |
|---|---|---|---|---|---|---|
| `id_via` | integer | > 0 | Não | PK | Identificador da via. | `1` |
| `bairro_id` | integer | bairro existente | Não | FK | Bairro ao qual a via sintética foi associada. | `1` |
| `nome` | varchar | 120, único | Não | — | Nome sintético. | `Via de Acesso 001` |
| `categoria` | varchar | local/coletora/arterial | Não | — | Hierarquia viária. | `coletora` |
| `pavimentada` | boolean | true/false | Não | — | Indica pavimentação. | `true` |
| `velocidade_max_kmh` | integer | 20 a 90 | Não | — | Velocidade máxima sintética. | `50` |
| `sentido` | varchar | unico/duplo | Não | — | Sentido de circulação. | `unico` |
| `comprimento_m` | numeric | (10,3), > 0 | Não | — | Comprimento do trecho. | `880.000` |
| `geom` | geometry | LineString, 31983 | Não | — | Traçado da via. | `(geometria)` |

## 5. Relacionamentos

| Origem | Destino | Tipo | Regra |
|---|---|---|---|
| `unidade_saude.bairro_id` | `bairro.id_bairro` | FK N:1 | Cada unidade pertence a um bairro. |
| `via_acesso.bairro_id` | `bairro.id_bairro` | FK N:1 | Cada via pertence a um bairro. |
| `unidade_saude.geom` | `bairro.geom` | Espacial | `ST_CoveredBy`: o ponto deve estar coberto pelo bairro referenciado. |
| `via_acesso.geom` | `bairro.geom` | Espacial | `ST_CoveredBy`: a linha deve estar totalmente coberta pelo bairro referenciado. |

## 6. Domínios

### `bairro.zona`
`norte`, `sul`, `leste`, `oeste`, `central`.

### `unidade_saude.tipo`
- `ubs`: Unidade Básica de Saúde.
- `upa`: Unidade de Pronto Atendimento.
- `hospital`: hospital sintético.
- `clinica_publica`: clínica pública sintética.

### `via_acesso.categoria`
`local`, `coletora`, `arterial`.

### `via_acesso.sentido`
`unico`, `duplo`.

## 7. Qualidade e validação

- Todas as geometrias são geradas não nulas e não vazias.
- `schema.sql` aplica `ST_IsValid` em `CHECK` constraints.
- Triggers impedem inserir uma unidade ou via fora do bairro referenciado.
- O SRID é tipado como 31983 em todas as geometrias.
- Há índices espaciais GiST nas três tabelas.
- O script `sql/verificacao.sql` confere quantidade, tipo geométrico, SRID, validade e coerência espacial.
- `scripts/validar_geracao.py` confere localmente os arquivos GeoJSON e o volume mínimo antes da carga no PostGIS.

## 8. Limitações

1. Todos os dados são sintéticos e não devem ser usados para decisões reais de saúde, mobilidade ou planejamento urbano.
2. Os bairros são células regulares de 1 km²; não representam limites administrativos reais.
3. As vias são linhas simplificadas e não formam uma rede viária real conectada.
4. População, renda e capacidade de atendimento foram geradas apenas para permitir consultas acadêmicas.
5. A localização aproximada do recorte serve somente para manter um SRID coerente com Minas Gerais.
