# GeoSaúde MG

Aplicação geográfica para exploração da distribuição e da proximidade de estabelecimentos de saúde em Minas Gerais.

**Autores:** Luccas Vinicius e Thiago Ker  
**Disciplina:** CSI803 — Banco de Dados Geográficos — UFOP

A interface foi concebida como uma prova de conceito de produto: o uso normal acontece no navegador; PostgreSQL/PostGIS e as ferramentas administrativas ficam no backend.

## Funcionalidades

- mapa temático dos 853 municípios de Minas Gerais;
- nome do município sob o cursor em indicador fixo, sem bloquear os pontos de saúde;
- estabelecimentos de saúde reais cadastrados no CNES;
- filtro por município e categoria de serviço;
- pesquisa por nome, município, tipo ou CNES;
- residência definida por geolocalização ou clique no mapa;
- ranking dos estabelecimentos mais próximos dentro de um raio escolhido;
- distância em linha reta calculada no PostGIS;
- linha visual entre residência e estabelecimento selecionado;
- áreas de cobertura de 2, 5 e 10 km com `ST_Buffer`;
- perfil municipal com quantidade de estabelecimentos e distribuição por categoria;
- comparação de até três estabelecimentos;
- persistência da residência apenas no `localStorage` do navegador;
- pgAdmin opcional para inspeção acadêmica do banco.

## Fontes públicas

### IBGE — Malha Municipal

A base inclui a malha municipal de Minas Gerais já preparada. Referência da fonte IBGE:

https://www.ibge.gov.br/geociencias/organizacao-do-territorio/malhas-territoriais.html

### Ministério da Saúde — CNES/OpenDataSUS

A base local inclui 57.740 registros selecionados do CNES de janeiro de 2026, após revisão de coordenadas, duplicidades e tipos sem ponto fixo de atendimento. Consultórios isolados permanecem em categoria própria. Consulte `data/README.md` para critérios e limitações. O CSV nacional não é necessário na execução:

https://dadosabertos.saude.gov.br/dataset/cnes_estabelecimentos_cadastrados

### OpenStreetMap

Utilizado somente como mapa-base da interface Leaflet.

## Arquitetura

```text
Navegador
  │
  │ HTTP / GeoJSON
  ▼
Flask + Gunicorn
  │
  │ SQL espacial
  ▼
PostgreSQL 16 + PostGIS 3.4
  ▲
  │ carga inicial
Importer ── arquivos locais em data/
```

Serviços Docker:

- `db`: PostgreSQL/PostGIS;
- `importer`: carga dos arquivos locais preparados;
- `app`: API Flask + frontend Leaflet;
- `pgadmin`: opcional, habilitado pelo perfil `admin`.

## Requisitos

- Docker Desktop ou Docker Engine com Docker Compose v2;
- acesso à internet na primeira construção para obter imagens e dependências Docker (os dados IBGE/CNES já estão incluídos);
- navegador com acesso à internet para carregar o mapa-base OpenStreetMap/Leaflet.

## Executar

No macOS ou Linux:

```bash
chmod +x start.sh reset.sh stop.sh admin.sh
./start.sh
```

O script:

1. escolhe portas livres;
2. constrói as imagens;
3. inicia o PostGIS;
4. importa os arquivos locais IBGE e CNES em uma transação;
5. valida os dados;
6. inicia a aplicação;
7. exibe e tenta abrir o endereço do portal.

A porta padrão da aplicação é `8080`, mas outra porta é escolhida automaticamente caso ela esteja ocupada.

## Comandos úteis

Parar sem apagar os dados:

```bash
./stop.sh
```

Recriar todo o banco e executar uma carga limpa:

```bash
./reset.sh
./start.sh
```

Abrir o pgAdmin opcional:

```bash
./admin.sh
```

Credenciais do pgAdmin:

```text
E-mail: admin@admin.com
Senha: admin
```

Servidor PostgreSQL:

```text
Banco: geosaude
Usuário: postgres
Senha: postgres
```

A porta PostgreSQL do host é exibida pelo `start.sh` e gravada localmente no arquivo `.env`.

## Operações espaciais utilizadas

- `ST_Covers`: verificação da relação espacial ponto-município (consulta de demonstração);
- `ST_Transform`: compatibilização entre SIRGAS 2000 e WGS 84;
- `ST_DWithin`: seleção de unidades dentro do raio definido pelo usuário;
- `ST_Distance`: distância em linha reta entre residência e estabelecimento;
- `ST_Buffer`: geração das áreas de cobertura;
- índices `GiST`: aceleração das consultas espaciais.

## Privacidade da residência

A localização definida como residência não é enviada para uma tabela de usuários nem persistida no banco. Ela permanece somente no `localStorage` do navegador e é enviada à API apenas como parâmetro das consultas de proximidade.

## Teste integrado

Após executar `./start.sh`, rode `python3 tests/test_api.py http://localhost:8080` (ajuste a porta se necessário).

## Próxima evolução

O projeto foi estruturado para permitir, sem alterar o MVP atual, a inclusão futura de malha viária OpenStreetMap + pgRouting para comparar distância em linha reta com menor caminho pela rede de vias.
