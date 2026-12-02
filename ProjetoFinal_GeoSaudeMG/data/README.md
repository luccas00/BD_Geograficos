# Base local — GeoSaúde MG

- `municipios_mg.geojson`: 853 municípios da malha IBGE fornecida. A competência exata da malha não está identificada no arquivo recebido.
- `estabelecimentos_mg.csv`: 57.740 registros selecionados do CNES de janeiro/2026.
- `populacao_mg_2026.csv`: estimativas de população IBGE de 01/07/2026; 853 códigos correspondentes à malha, 21.460.311 habitantes. Fonte: https://ftp.ibge.gov.br/Estimativas_de_Populacao/Estimativas_2026/POP2026_20261029.xlsx.
- `validacao.json`: contagens e critérios da preparação offline.

## Critérios do recorte

A base anterior tinha 61.536 registros ativos com coordenadas válidas dentro de MG. Na revisão foram excluídos, em sequência, 1.194 registros com coordenada a mais de 0,01 grau do polígono do município cadastrado (tolerância angular aproximada de 1 km), 2.601 registros de tipos sem ponto fixo de atendimento presencial para fins deste portal e 1 duplicidade de alta confiança. Os 163 conflitos municipais menores foram mantidos, sem alterar a posição nem o município declarado. O arquivo `validacao.json` discrimina os tipos excluídos. A exclusão é um recorte do projeto, não uma afirmação de que o cadastro original seja inválido.

Consultórios isolados (28.213) possuem categoria própria; pessoas físicas (16.639) foram mantidas quando elegíveis. Identificadores numéricos de 11 dígitos presentes nos nomes foram removidos por precaução. CNES distintos com endereço ou coordenadas compartilhadas não são removidos automaticamente: a deduplicação exige nome, razão social, município, logradouro, número, tipo e coordenada iguais. O menor CNES é conservado nesses casos. O CSV não possui bairro.

As contagens correspondem à base filtrada, não ao total oficial do CNES, nem garantem atendimento disponível ou inexistência de serviços em municípios sem registros. Há 851 municípios com pelo menos um registro elegível.

## Regenerar offline

O arquivo nacional não é necessário para executar o sistema. Para regenerar a base com o original disponível:

```bash
python3 -m pip install 'shapely>=2,<3'
python3 importer/prepare_data.py /caminho/cnes_estabelecimentos_cadastrados_jan_2026.csv
```

A carga usa exclusivamente os arquivos locais e PostGIS para as geometrias e consultas. A distância é em linha reta, não uma rota pelas vias.

## Enriquecimento V9

Os 57.740 CNES do recorte foram cruzados com o CSV original ativo de MG, sem alterar os campos anteriores nem excluir registros. Novos campos: `complemento`, `cep` (8 dígitos, sem hífen), `natureza_juridica` (código e descrição originais) e `grupo_natureza_juridica` (rótulos normalizados). Não há consulta de CEP externa. O CEP tem formato válido, mas não foi confirmado junto aos Correios. CNPJ, e-mail e CPF não foram acrescentados. Bairro permanece vazio por ausência na origem.

Grupos jurídicos: 45.507 privados, 10.693 públicos e 1.540 sem fins lucrativos. 26.927 complementos e 57.740 CEPs e naturezas jurídicas preenchidos. São 1.467 localizações de coordenadas iguais, abrangendo 4.162 CNES distintos (maior grupo: 59). O mapa agrupa apenas coincidências exatas e disponibiliza a lista individual; não infere vínculos entre pessoas físicas e empresas.

O comando `prepare_data.py` inclui o enriquecimento. Para apenas enriquecer um recorte existente, execute `python3 importer/enrich_data.py /caminho/cnes_estabelecimentos_cadastrados_jan_2026.csv`.

## Vínculo SUS (V10)

Fonte: DATASUS, CNES ST MG, `STMG2601.dbc`, competência 202601. O arquivo contém 61.602 CNES únicos. O recorte tem 57.740 correspondências, sem divergência municipal: 14.114 vinculados (`1`), 43.626 não vinculados (`0`), nenhum desconhecido (vazio). O campo é booleano anulável no banco. Não se infere vínculo pela natureza jurídica. Não equivale a garantia de atendimento.

Após regenerar o recorte original, execute `python3 importer/enrich_sus.py /caminho/STMG2601.dbc` para recuperar o campo. O DBC bruto não integra a entrega.
