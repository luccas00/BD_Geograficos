# Mapa Temático — Distribuição Global da Atividade Sísmica

Trabalho desenvolvido para a disciplina **CSI803 — Banco de Dados Geográficos**, da Universidade Federal de Ouro Preto (UFOP).

O objetivo foi obter dados geográficos disponíveis na Web, realizar um tratamento básico desses dados e produzir no QGIS um mapa temático que permitisse visualizar a distribuição recente da atividade sísmica no mundo.

## Integrantes

- **Luccas Vinicius** — 20.1.8015
- **Thiago Ker** — 23.2.8019

## Tema

O mapa representa os terremotos registrados mundialmente nos últimos 30 dias.

Os eventos foram organizados em três faixas de magnitude:

- **Fracos:** 1.0 ≤ M < 2.5
- **Médios:** 2.5 ≤ M < 4.5
- **Fortes:** M ≥ 4.5

No mapa final, cada faixa possui uma cor e um tamanho de símbolo diferentes. Nos eventos fortes, o tamanho do círculo também varia de acordo com a magnitude registrada.

## Fonte dos dados

Os dados foram obtidos no **U.S. Geological Survey (USGS) — Earthquake Hazards Program**, em formato GeoJSON.

Foram utilizados os feeds do último mês:

- terremotos de magnitude 1.0+;
- terremotos de magnitude 2.5+;
- terremotos de magnitude 4.5+.

Data utilizada para a coleta: **30/11/2026**.

O mapa-base utilizado no QGIS é proveniente do **OpenStreetMap**.

## Tratamento realizado

Os feeds do USGS possuem sobreposição entre si. Por exemplo, um terremoto de magnitude 5 pode aparecer nos arquivos 1.0+, 2.5+ e 4.5+.

Por esse motivo, os arquivos foram consolidados antes da visualização. Os eventos repetidos foram identificados pelo `id` fornecido pelo USGS e removidos, mantendo-se a versão mais atualizada de cada registro.

Após o tratamento, a base final ficou com **7.447 terremotos únicos**.

Também foram realizados os seguintes ajustes:

- extração da profundidade da geometria GeoJSON para o campo `depth_km`;
- manutenção de longitude e latitude na geometria de ponto;
- criação de classes de magnitude;
- criação de campos auxiliares para facilitar a visualização no QGIS.

## Representação no mapa

A simbologia final foi organizada da seguinte forma:

| Classe | Magnitude | Representação |
|---|---:|---|
| Fracos | 1.0 a 2.4 | Verde claro |
| Médios | 2.5 a 4.4 | Laranja |
| Fortes | ≥ 4.5 | Vermelho |

Os símbolos também aumentam de tamanho conforme a classe de magnitude. Para os terremotos fortes, o tamanho é proporcional ao valor de magnitude do evento.

## Estrutura da pasta

```text
MapaTematico/
├── Mapa Temático.pdf
├── Mapa Temático.png
├── Mapa.qgz
├── Relatorio.pdf
└── dados/
    ├── 1.0_month.geojson
    ├── 2.5_month.geojson
    ├── 4.5_month.geojson
    └── terremotos_mes_tratado.geojson
```

### Arquivos principais

- `Mapa.qgz`: projeto do QGIS.
- `Mapa Temático.pdf`: mapa exportado em PDF.
- `Mapa Temático.png`: mapa exportado como imagem.
- `Relatorio.pdf`: entrega final com a descrição do trabalho e o mapa.
- `dados/terremotos_mes_tratado.geojson`: base consolidada utilizada na visualização.

## Como abrir o projeto

1. Instale o [QGIS](https://qgis.org/).
2. Baixe ou clone este repositório.
3. Abra o arquivo `Mapa.qgz`.
4. Caso o QGIS solicite a localização da camada de dados, indique o arquivo:
   `dados/terremotos_mes_tratado.geojson`.
5. O mapa-base utiliza o OpenStreetMap através de XYZ Tiles e, portanto, precisa de conexão com a Internet para ser exibido.

## Resultado

O mapa evidencia a concentração de terremotos ao longo das principais regiões tectonicamente ativas, principalmente no entorno do Oceano Pacífico, incluindo a costa oeste das Américas, Japão, Filipinas, Indonésia, Papua-Nova Guiné e Nova Zelândia.

A visualização também mostra que os terremotos não se distribuem de maneira uniforme pelo planeta, formando faixas associadas principalmente aos limites entre placas tectônicas.

## Fontes

- **USGS — Earthquake Hazards Program:** dados dos eventos sísmicos.
- **OpenStreetMap:** mapa-base.
- **QGIS:** elaboração e exportação do mapa temático.

## Repositório

Este trabalho está disponível em:

https://github.com/luccas00/BD_Geograficos/tree/main/MapaTematico
