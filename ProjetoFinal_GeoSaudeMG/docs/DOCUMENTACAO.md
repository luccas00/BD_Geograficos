# Documentação funcional e técnica — GeoSaúde MG

## 1. Problema

A presença de um estabelecimento de saúde em um município não informa, por si só, quão próximo esse serviço está de uma residência ou como a oferta está distribuída territorialmente. O GeoSaúde MG permite explorar espacialmente os estabelecimentos cadastrados no CNES dentro de Minas Gerais e responder perguntas de proximidade e distribuição.

## 2. Objetivo

Disponibilizar uma interface cartográfica simples para:

- identificar estabelecimentos próximos de uma residência;
- comparar distâncias em linha reta;
- filtrar serviços por tipo e município;
- visualizar concentração de estabelecimentos por município;
- analisar áreas de cobertura simples;
- comparar estabelecimentos selecionados.

## 3. Dados

### Município

Fonte: malha municipal do IBGE fornecida ao projeto.

Atributos principais:

- `cd_mun`;
- `nome`;
- `area_km2`;
- `geom` — `MultiPolygon`, SRID 4674.

### Estabelecimento

Fonte: CNES/OpenDataSUS 2026.

Atributos principais:

- CNES;
- nome fantasia;
- razão social;
- tipo e categoria;
- endereço;
- município associado espacialmente;
- latitude/longitude;
- `geom` — `Point`, SRID 4326.

## 4. Modelo espacial

```text
MUNICIPIO (MultiPolygon)
    1
    │ contém espacialmente
    N
ESTABELECIMENTO (Point)
```

A relação entre estabelecimento e município é calculada por geometria durante a carga, não apenas por código textual.

## 5. Consultas principais

### Unidade mais próxima

O ponto da residência é construído em WGS 84 e convertido para `geography`. `ST_DWithin` reduz a busca ao raio selecionado e `ST_Distance` ordena os resultados.

### Área de cobertura

`ST_Buffer` é aplicado sobre `geography`, portanto o raio é informado em metros. O polígono resultante volta ao frontend em GeoJSON.

### Mapa temático

A API agrega a quantidade de estabelecimentos por município e devolve os limites municipais simplificados apenas para visualização.

## 6. Interface

O produto não expõe conceitos acadêmicos na tela principal. O usuário encontra:

- busca global;
- definição de residência;
- filtros;
- ranking de proximidade;
- mapa temático;
- perfil municipal;
- painel de detalhes;
- comparação.

A contextualização acadêmica e os autores ficam em "Sobre o projeto".

## 7. Limitações

- a distância atual é geodésica/em linha reta e não considera a rede viária;
- a qualidade do ponto depende das coordenadas cadastradas no CNES;
- o mapa-base depende do serviço público de tiles do OpenStreetMap;
- a carga inicial depende da disponibilidade das fontes públicas.

## 8. Evolução futura

Importar a rede viária do OpenStreetMap para PostGIS/pgRouting e calcular menor caminho entre residência e estabelecimento, comparando distância linear e distância pela rede.
