# CLAUDE.md — diogoprov.github.io

Site Quarto do Biodiversity Synthesis Lab (Diogo B. Provete, INBIO/UFMS),
publicado em <https://provetelab.org/>. O usuário faz push direto no `main`; o GitHub
Actions renderiza e publica. **Commit/push só quando ele pedir.**

Criado em 23/10/2026 importando a memória do Claude Code
(`~/.claude/projects/-Users-diogoborgesprovete-GitHub-diogoprov-github-io/memory/`).

## Regras editoriais

- **A página Projects lista apenas projetos financiados.** Projetos de estudante sem
  financiamento (ex.: doutorado da Ana Paula com abelhas sem ferrão) não entram. O FrogNet
  é financiado, mas a PI é a Liliana Piatti; o laboratório é colaborador.
- **Publicações:** `publications.qmd` renderiza de `data/publications.yml`. A lista
  do `cv.qmd` sai do mesmo arquivo (`pubs_cv()`, em `R/pubs.R`): editar só o YAML.
  Exceção: os resumos de congresso são escritos à mão em `publications.qmd` e `cv.qmd`.
- **Nunca adivinhar datas ou fatos** de news ou de entradas bibliográficas: perguntar.
  Correções bibliográficas devem ser conferidas no Crossref.
- O sublinhado marca orientados do Diogo, em Publications e no CV. A marcação
  (`[Nome]{.underline}`) fica em `data/publications.yml` e nos resumos de congresso. **Ganci, C.C. não é orientada dele** (foi
  do Maurício).

## Ambiente

- A cópia de trabalho mudou em 21/10/2026 para `~/GitHub/diogoprov.github.io` (clone novo).
  A cópia da OneDrive (`~/Library/CloudStorage/OneDrive-Pessoal/website_github/`) está
  **aposentada** e ia ser renomeada para `-OLD`: não editar. Os placeholders online-only da
  OneDrive travavam git e quarto, e ela marcava bit de execução em ~100 arquivos.
- **renv está desligado de propósito** pelo `.Renviron` gitignored
  (`RENV_CONFIG_AUTOLOADER_ENABLED`); `renv.lock` é sobra do template. **Não rodar
  `renv::restore()`.** O render precisa só de `yaml`; `scholar` é usado apenas por
  `scripts/fetch_metrics.R` e é instalado na CI.
- Build local: R 4.6.1 e Quarto 1.8.26 (versões da CI).

## Pendências (conferidas no site em 31/12/2026)

1. **Research** — manter as 4 linhas do Lattes mais a de métodos quantitativos. Falta o título exato da linha 1 no Lattes (o usuário vai mandar). O
   Provete 2013 (*Natureza & Conservação*, ecofilogenia) fica na página: **não sinalizar
   como fora de tópico**.
2. **People** — faltam as linhas "Now: …" de Acero-Murcia, Philip Soares, Laura Bonin, Iara
   Coimbra e Beatriz Oliveira.
3. **Publications** — falta o bloco "Selected papers" no topo (o usuário escolhe 3–5) e o
   filtro por tópico. A busca por texto e o filtro por ano já existem.
4. **Teaching** — o layout em cards está em espera (só funciona com uma imagem por curso).

Os itens 1 a 3 dependem de informação do usuário antes de qualquer trabalho. Propostas de
prazo mais longo estão em `PLANO-MELHORIAS-SITE.md`.
