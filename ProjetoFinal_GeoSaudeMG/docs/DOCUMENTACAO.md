# Documentação técnica — GeoSaúde MG V10

## Problema e solução

Localizar estabelecimentos de saúde próximos a uma residência e explorar sua distribuição nos municípios mineiros. O portal web utiliza Flask, Leaflet, PostgreSQL/PostGIS e dados públicos locais de IBGE/CNES. Não calcula rotas nem garante disponibilidade de atendimento.

## Modelo geográfico

```text
MUNICIPIO (MultiPolygon, EPSG:4674)
  PK cd_mun
  1 ───────── N ESTABELECIMENTO (Point, EPSG:4326)
                 FK municipio_cd; UNIQUE cnes
```

A chave estrangeira referencia o município declarado no CNES. A preparação offline verifica a posição contra os polígonos; pequenas divergências (163) são mantidas. A consulta de demonstração com `ST_Covers` verifica a associação espacial, sem confundi-la com a relação cadastral. `carga_dados` registra fonte, referência, URL, data de carga e contagem.

### Dicionário de dados

| Município | Tipo | Descrição |
|---|---|---|
| cd_mun | varchar(7) | Código IBGE, chave primária |
| nome | varchar(120) | Nome municipal |
| area_km2 | numeric | Área calculada no PostGIS |
| populacao | integer | Estimativa IBGE |
| ano_populacao | smallint | Ano da estimativa (2026) |
| geom | MultiPolygon 4674 | Malha municipal |

| Estabelecimento | Tipo | Descrição |
|---|---|---|
| id | bigserial | Chave primária interna |
| cnes | varchar(20) | Código CNES único |
| nome_fantasia / razao_social | varchar(220) | Identificação cadastral |
| tipo / categoria | varchar(180) / varchar(80) | Tipo CNES e categoria derivada |
| logradouro / numero | varchar(220) / varchar(80) | Endereço cadastrado |
| bairro | varchar(160) | Não consta na fonte; vazio |
| complemento / cep | text / varchar(8) | Complemento e CEP normalizado |
| telefone | varchar(120) | Telefone cadastral |
| natureza_juridica / grupo_natureza_juridica | text / text | Código e descrição oficiais; grupo normalizado |
| vinc_sus | boolean, anulável | Vínculo cadastral SUS do DATASUS ST (202601) |
| municipio_cd / municipio_nome | varchar(7) / varchar(120) | Município declarado, chave estrangeira e nome |
| latitude / longitude | double precision | Coordenadas originais |
| geom | Point 4326 | Posição geográfica |

## Operações espaciais

- `ST_DWithin` com `geography`: filtro por raio em metros.
- `ST_Distance` com `geography`: distância geodésica em linha reta, exibida em km.
- `ST_Buffer` com `geography`: círculo de proximidade (não cobertura assistencial oficial).
- `ST_Transform`, `ST_Covers`: compatibilização de SRID e relação ponto-polígono em consulta de demonstração.
- `ST_Area`: área territorial em km².
- GiST de geometria e `geography`, índices B-tree para grupo jurídico, posição, município e categoria.

## API e comportamento

| Rota GET | Resultado |
|---|---|
| `/api/health`, `/api/summary` | Saúde do banco, totais e fontes |
| `/api/municipios`, `/api/municipios/list` | GeoJSON e lista de municípios |
| `/api/municipios/<cd_mun>/stats` | Perfil, população e indicadores |
| `/api/estabelecimentos` | Pontos filtrados, contagem de CNES na mesma posição |
| `/api/estabelecimentos/<id>` | Detalhes, endereço e distância opcional |
| `/api/estabelecimentos/<id>/local` | CNES distintos na mesma coordenada, com os filtros atuais |
| `/api/estabelecimentos/<id>/coverage` | Buffer em GeoJSON |
| `/api/nearest` | Ranking de proximidade |
| `/api/search` | Busca global |

Os filtros de pontos e proximidade incluem município, categoria, grupo jurídico, vínculo SUS e raio (quando há residência). A busca global respeita apenas o filtro SUS; as estatísticas municipais permanecem independentes. A consulta de pontos usa a janela visível e limite de registros; a lista de coordenadas compartilhadas não sofre esse limite. O marcador numerado não agrupa pontos diferentes por distância e não move coordenadas.

## Dados e validação

Malha de 853 municípios, população estimada em 01/07/2026 e 57.740 CNES ativos selecionados da competência janeiro/2026. Os arquivos preparados, critérios e contagens estão em `data/`. Não há download das bases em tempo de execução. População e estabelecimento são de referências temporais diferentes; os indicadores descrevem cadastros selecionados, não capacidade assistencial.

## Testes e entrega

Após `./start.sh`, executar `python3 tests/test_api.py http://localhost:8080`. Conferir manualmente: hover do município, filtros combinados e limpeza dos filtros; residência arrastável, ranking e distância; detalhes, comparação, cobertura e quatro indicadores temáticos; marcador numerado e abertura de cada CNES; zoom e layout. O mapa-base precisa de internet. As coordenadas da residência não são persistidas no banco, mas são enviadas como parâmetros de consulta à API local.
