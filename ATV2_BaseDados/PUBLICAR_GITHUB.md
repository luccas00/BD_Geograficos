# Publicação no GitHub

A publicação precisa ser feita em uma conta do grupo.

## GitHub CLI (mais rápido)

Na pasta do projeto:

```bash
git init
git add .
git commit -m "Entrega CSI803 - base geografica"
gh repo create csi803-base-geografica-saude --public --source=. --remote=origin --push
```

## Pelo site

1. Crie um repositório público vazio no GitHub.
2. Na pasta do projeto execute:

```bash
git init
git add .
git commit -m "Entrega CSI803 - base geografica"
git branch -M main
git remote add origin URL_DO_REPOSITORIO
git push -u origin main
```

3. Confirme no GitHub se `README.md`, `DICIONARIO.md`, `LICENSE`, `sql/`, `dados/`, `scripts/` e `docs/` estão visíveis.
4. Execute o teste em banco limpo antes do envio final.
