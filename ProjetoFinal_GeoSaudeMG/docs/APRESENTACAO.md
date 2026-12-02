# Roteiro de apresentação — GeoSaúde MG

**Autores:** Luccas Vinicius e Thiago Ker  
**Duração alvo:** até 10 minutos

## 1. Abertura — Luccas

Apresentar o problema: uma lista de unidades não mostra distribuição territorial nem proximidade a partir da residência do usuário.

Apresentar a solução em uma frase:

> O GeoSaúde MG é um sistema geográfico que combina dados oficiais do IBGE e CNES para localizar, filtrar e comparar estabelecimentos de saúde em Minas Gerais.

## 2. Arquitetura e dados — Luccas

Mostrar rapidamente:

```text
Leaflet → Flask → PostGIS
                 ↑
              IBGE/CNES
```

Explicar:

- municípios são polígonos do IBGE;
- estabelecimentos são pontos do CNES;
- Docker reproduz todo o ambiente;
- o município de cada unidade é validado pela própria geometria.

## 3. Demonstração principal — Thiago

1. abrir o portal;
2. mostrar o mapa temático de MG;
3. selecionar um município;
4. mostrar o perfil municipal;
5. definir residência por clique no mapa;
6. escolher uma categoria e um raio;
7. mostrar a lista das unidades mais próximas;
8. selecionar uma unidade e destacar a linha até a residência;
9. exibir cobertura de 5 km;
10. selecionar duas ou três unidades e abrir a comparação.

## 4. Banco geográfico — Thiago

Explicar as operações que sustentam a demo:

- `ST_Covers`;
- `ST_Transform`;
- `ST_DWithin`;
- `ST_Distance`;
- `ST_Buffer`;
- índices GiST.

Destacar que o cálculo de proximidade acontece no PostGIS, e não apenas no JavaScript do mapa.

## 5. Encerramento — Luccas

Limitação atual:

> A versão atual calcula distância em linha reta. Como evolução, a rede viária do OpenStreetMap pode ser incorporada com pgRouting para calcular rotas reais.

Fechar reforçando que o sistema usa dados públicos reais e entrega um caso de uso completo de banco de dados geográfico, da ingestão à visualização.
