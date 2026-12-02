# Prova 2 — Banco de Dados Geográficos

Projeto utilizado para execução das consultas da Prova 2 da disciplina
CSI803 — Banco de Dados Geográficos.

O ambiente utiliza PostgreSQL, PostGIS, Docker e pgAdmin.

## Estrutura

```text
Prova2/
├── docker-compose.yml
├── start.sh
├── reset.sh
├── README.md
├── Relatorio.pdf
├── docker/
│   ├── restore.sh
│   └── servers.json
├── dataset/
│   ├── restore.sql
│   └── arquivos .dat
└── consultas/
    └── consultas.sql
```

## Requisitos

- Docker Desktop
- QGIS para visualização e validação espacial

## Dataset

Antes da primeira execução, coloque na pasta `dataset/` o arquivo
`restore.sql` e todos os arquivos `.dat` fornecidos para a atividade.

## Execução

No macOS/Linux:

```bash
chmod +x start.sh reset.sh docker/restore.sh
./start.sh
```

O script inicia PostgreSQL/PostGIS, executa a restauração do banco,
valida a tabela de municípios e inicia o pgAdmin.

## pgAdmin

O endereço é exibido pelo `start.sh`. Normalmente:

```text
http://localhost:5051
```

Credenciais:

```text
E-mail: admin@admin.com
Senha: admin
```

O servidor `Prova2 - Minas Gerais` já é cadastrado automaticamente.

Na primeira conexão ao PostgreSQL:

```text
Senha: postgres
```

Marque `Save Password`.

## QGIS

Utilize os valores exibidos pelo `start.sh`. Normalmente:

```text
Host: localhost
Porta: 55432
Banco: geosql_minasgerais
Usuário: postgres
Senha: postgres
```

## Consultas

As consultas selecionadas estão em:

```text
consultas/consultas.sql
```

Questões: **1, 2, 4, 6, 7, 9 e 10**.

## Reset do ambiente

Para remover os volumes e reconstruir o ambiente:

```bash
./reset.sh
```
