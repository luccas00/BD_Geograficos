# Base local — GeoSaúde MG

- `municipios_mg.geojson`: 853 municípios da malha IBGE fornecida. A competência exata da malha não está identificada no arquivo recebido.
- `estabelecimentos_mg.csv`: 57.740 registros selecionados do CNES de janeiro/2026.
- `validacao.json`: contagens e critérios da preparação offline.

## Critérios do recorte

A base anterior tinha 61.536 registros ativos com coordenadas válidas dentro de MG. Na revisão foram excluídos, em sequência, 1.194 registros com coordenada a mais de 0,01 grau do polígono do município cadastrado (tolerância angular aproximada de 1 km), 2.601 registros de tipos sem ponto fixo de atendimento presencial para fins deste portal e 1 duplicidade de alta confiança. Os 163 conflitos municipais menores foram mantidos, sem alterar a posição nem o município declarado. O arquivo `validacao.json` discrimina os tipos excluídos. A exclusão é um recorte do projeto, não uma afirmação de que o cadastro original seja inválido.

Consultórios isolados (28.213) possuem categoria própria; pessoas físicas (16.639) foram mantidas quando elegíveis. Identificadores numéricos de 11 dígitos presentes nos nomes foram removidos por precaução. CNES distintos com endereço ou coordenadas compartilhadas não são removidos automaticamente: a deduplicação exige nome, razão social, município, endereço completo, tipo e coordenada iguais. O menor CNES é conservado nesses casos. O CSV não possui bairro.

As contagens correspondem à base filtrada, não ao total oficial do CNES, nem garantem atendimento disponível ou inexistência de serviços em municípios sem registros. Há 851 municípios com pelo menos um registro elegível.

## Regenerar offline

O arquivo nacional não é necessário para executar o sistema. Para regenerar a base com o original disponível:

```bash
python3 -m pip install 'shapely>=2,<3'
python3 importer/prepare_data.py /caminho/cnes_estabelecimentos_cadastrados_jan_2026.csv
```

A carga usa exclusivamente os arquivos locais e PostGIS para as geometrias e consultas. A distância é em linha reta, não uma rota pelas vias.
