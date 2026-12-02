Dataset - Prova 2

Os arquivos do dataset não estão incluídos neste repositório por causa do tamanho.

Para executar o projeto, baixe o dataset pelo link abaixo:

https://drive.google.com/file/d/1KL8__8H_uSVdMzux7P44c_SqaIWPapKj/view

Após o download, extraia o conteúdo do arquivo dentro desta pasta:

dataset/

A pasta deve conter os arquivos utilizados pelo restore, incluindo:

- restore.sql
- arquivos .dat
- toc.dat, quando presente no pacote original

Estrutura esperada:

dataset/
├── restore.sql
├── 4752.dat
├── 4754.dat
├── 4756.dat
├── ...
├── 4795.dat
└── toc.dat

Após adicionar os arquivos, execute o projeto a partir da raiz:

./start.sh

O script irá:

- iniciar o PostgreSQL/PostGIS;
- criar as roles necessárias;
- restaurar automaticamente o banco geosql_minasgerais;
- configurar o schema geodata;
- validar a carga dos dados;
- iniciar o pgAdmin.

Credenciais do pgAdmin:

E-mail: admin@admin.com
Senha: admin

Na primeira conexão com o servidor PostgreSQL:

Usuário: postgres
Senha: postgres

Observação:
Os arquivos originais do dataset não são modificados pelo projeto.
Eles são montados no container Docker apenas para realizar a restauração do banco.