# GeoSaúde MG

Aplicação geográfica para exploração da distribuição e da proximidade de estabelecimentos de saúde em Minas Gerais.

**Autores:** Luccas Vinicius e Thiago Ker  
**Disciplina:** CSI803 — Banco de Dados Geográficos — UFOP

A interface foi concebida como uma prova de conceito de produto: o uso normal acontece no navegador; PostgreSQL/PostGIS e as ferramentas administrativas ficam no backend.

Apresentacao: https://www.youtube.com/watch?v=5KzfejUs0uo

## Funcionalidades

- mapa temático dos 853 municípios de Minas Gerais;
- nome do município sob o cursor em indicador fixo, sem bloquear os pontos de saúde;
- estabelecimentos de saúde reais cadastrados no CNES;
- filtro por município, categoria de serviço e grupo jurídico (público, privado ou sem fins lucrativos);
- filtro independente de vínculo SUS (DATASUS, janeiro/2026);
- endereço cadastral com complemento e CEP, natureza jurídica oficial;
- marcador numerado para coordenadas exatamente iguais, com lista de CNES independentes;
- pesquisa por nome, município, tipo ou CNES;
- residência definida por geolocalização ou clique no mapa;
- ranking dos estabelecimentos mais próximos dentro de um raio escolhido;
- distância em linha reta calculada no PostGIS;
- linha visual entre residência e estabelecimento selecionado;
- áreas de cobertura de 2, 5 e 10 km com `ST_Buffer`;
- perfil municipal com população estimada de 2026, área, densidade demográfica, estabelecimentos por 10 mil habitantes e habitantes por estabelecimento;
- quatro indicadores selecionáveis no mapa temático, com legenda correspondente;
- comparação de até três estabelecimentos;
- persistência da residência apenas no `localStorage` do navegador;
- pgAdmin opcional para inspeção acadêmica do banco.

## Fontes públicas

### IBGE — Malha Municipal

A base inclui a malha municipal de Minas Gerais já preparada. Referência da fonte IBGE:

https://www.ibge.gov.br/geociencias/organizacao-do-territorio/malhas-territoriais.html

### IBGE — Estimativas de população 2026

O recorte local `data/populacao_mg_2026.csv` contém os 853 municípios mineiros, cruzados pelo código IBGE, com referência de 01/07/2026. Total: 21.460.311 habitantes. Os indicadores combinam população 2026, área calculada no PostGIS e CNES filtrado de janeiro/2026; não representam capacidade ou acesso assistencial.

https://ftp.ibge.gov.br/Estimativas_de_Populacao/Estimativas_2026/POP2026_20261029.xlsx

### Ministério da Saúde — CNES/OpenDataSUS

A base local inclui 57.740 registros selecionados do CNES de janeiro de 2026, após revisão de coordenadas, duplicidades e tipos sem ponto fixo de atendimento. Consultórios isolados permanecem em categoria própria. Consulte `data/README.md` para critérios e limitações. O CSV nacional não é necessário na execução:

https://dadosabertos.saude.gov.br/dataset/cnes_estabelecimentos_cadastrados

### DATASUS — vínculo SUS

`STMG2601.dbc` (CNES ST, MG, janeiro/2026), obtido em https://datasus.saude.gov.br/transferencia-de-arquivos/. Cruzamento por CNES com validação do município: 57.740 correspondências, 14.114 vinculados, 43.626 não vinculados. Apenas o campo `vinc_sus` é incorporado; não há dados pessoais adicionais.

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

## Executar (Windows, macOS e Linux)

1. Instale e inicie o Docker Desktop (Windows/macOS) ou Docker Engine com Compose v2 (Linux). No Windows, utilize Linux containers.
2. Extraia o ZIP ou clone o repositório. Mantenha as pastas `app`, `importer`, `sql` e `data` na raiz do projeto.
3. Execute o comando correspondente ao seu sistema operacional.

### Windows

Dê dois cliques em `start.bat` na pasta do projeto ou, no PowerShell/CMD aberto nessa pasta, execute:

```powershell
.\start.bat
```

Não é necessário instalar Git Bash, WSL como terminal, Python ou PostgreSQL separadamente. O script usa o Windows PowerShell já disponível no Windows. O Docker Desktop pode utilizar WSL 2 internamente, conforme sua instalação.

### macOS e Linux

Abra um terminal na raiz do projeto e execute:

```bash
bash start.sh
```

Não é necessário executar `chmod` quando o script é chamado com `bash`. Se desejar usar `./start.sh`, conceda permissão com `chmod +x start.sh stop.sh reset.sh admin.sh`.

### O que acontece na inicialização

O script de cada sistema operacional:

1. verifica o Docker e libera as portas dos containers do próprio projeto, preservando os volumes;
2. escolhe portas livres e registra a configuração em `.env`;
3. constrói as imagens;
4. inicia o PostGIS;
5. importa os arquivos locais IBGE (malha e população) e CNES em uma transação;
6. verifica o código de saída do importador;
7. inicia a aplicação e aguarda o healthcheck;
8. exibe e tenta abrir o endereço do portal.

A porta padrão da aplicação é `8080`, mas outra porta é escolhida automaticamente caso ela esteja ocupada. Use a URL exibida no terminal, normalmente http://localhost:8080.

## Comandos úteis

| Operação | Windows (PowerShell/CMD) | macOS / Linux |
| --- | --- | --- |
| Iniciar | `.\start.bat` | `bash start.sh` |
| Parar sem apagar dados | `.\stop.bat` | `bash stop.sh` |
| Recriar banco do zero | `.\reset.bat` | `bash reset.sh` |
| Abrir pgAdmin | `.\admin.bat` | `bash admin.sh` |
| Ver containers | `docker compose ps -a` | `docker compose ps -a` |
| Ver logs do importador | `docker compose logs importer` | `docker compose logs importer` |
| Ver logs da aplicação | `docker compose logs app` | `docker compose logs app` |

**Atenção:** o reset remove os volumes e dados locais. No Windows, o script solicita confirmação. Após o reset, execute novamente o script de inicialização.

### Problemas comuns

- **Docker não está disponível:** abra o Docker Desktop, aguarde o engine iniciar e execute novamente o script. No Linux, verifique o serviço Docker e suas permissões.
- **`/app/import.sh: line 2: set: pipefail` ou erros com `\r`:** os scripts Bash devem usar LF. O `.gitattributes` preserva LF no Git e o Dockerfile do importador normaliza CRLF durante o build. Execute o script atualizado; se necessário, execute `docker compose build --no-cache importer` e inicie novamente. Não é necessário apagar o banco.
- **Arquivos indisponíveis no Windows:** confirme que a pasta do projeto está acessível ao Docker Desktop, especialmente se estiver em uma unidade externa ou de rede.
- **A aplicação não iniciou:** confira `docker compose ps -a` e os logs do serviço indicado pelo script.
- **Mapa-base não aparece:** confirme a conexão com a internet. Os dados IBGE/CNES já estão incluídos, mas os tiles e o Leaflet são externos.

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

A porta PostgreSQL do host é exibida pelo script de inicialização e gravada localmente no arquivo `.env`.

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

Após iniciar o sistema, execute `python3 tests/test_api.py http://localhost:8080` (macOS/Linux) ou `py -3 tests/test_api.py http://localhost:8080` (Windows). Ajuste a porta se necessário. Python no host é opcional, necessário apenas para executar esse teste.

## Limitações e escopo final

- A distância é exclusivamente em linha reta. Não há roteamento.
- O grupo jurídico é independente do vínculo SUS. O vínculo cadastral não garante atendimento imediato ou de todas as especialidades.
- Coordenadas iguais não comprovam endereço ou vínculo jurídico comum. O agrupamento não altera os pontos nem elimina CNES. Não há clustering por distância: o mapa mantém o limite de 2.500 registros por consulta e recomenda aproximar o zoom quando truncado.
- Filtros afetam os pontos do mapa, os grupos sobrepostos e a lista de próximos. A busca global respeita apenas o filtro SUS; indicadores municipais permanecem independentes dos filtros.
- Bairro não consta no arquivo original; complemento e CEP são exibidos conforme disponíveis.
- As bases são locais; o Leaflet e os tiles do mapa-base ainda precisam de internet. Credenciais Docker são destinadas ao ambiente acadêmico local, não à produção.

