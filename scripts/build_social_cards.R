# build_social_cards.R -----------------------------------------------------
# Draw the 1200 x 630 images shown when a link to the site is shared
# (assets/images/social/*.png). Each page names its card in `image:`; lessons
# and news posts inherit theirs from the _metadata.yml of the folder.
#
# Run from the project root only when adding or changing a card, then commit
# the images (the site build does not run this script):
#   Rscript scripts/build_social_cards.R             # all cards
#   Rscript scripts/build_social_cards.R talks hfc   # only these
# Requires the pagedown package and Chrome.
# --------------------------------------------------------------------------

cards <- read.table(sep = "|", strip.white = TRUE, header = TRUE, quote = "",
                    encoding = "UTF-8", text = "
id                       | eyebrow                      | title
lab                      |                              |
research                 | Biodiversity Synthesis Lab   | Research
projects                 | Biodiversity Synthesis Lab   | Projects
software                 | Biodiversity Synthesis Lab   | Software
publications             | Biodiversity Synthesis Lab   | Publications
people                   | Biodiversity Synthesis Lab   | People
talks                    | Biodiversity Synthesis Lab   | Talks
news                     | Biodiversity Synthesis Lab   | Lab news
join-us                  | Biodiversity Synthesis Lab   | Join us
cv                       | Curriculum vitae             | Diogo B. Provete
ensino                   | Biodiversity Synthesis Lab   | Ensino
comunidades-lenticos     | Disciplina de graduação · UFMS     | Comunidades de ambientes lênticos
ecologia-urbana          | Disciplina de graduação · UFMS     | Ecologia Urbana
ecologia-interacoes      | Disciplina de graduação · UFMS     | Ecologia de interações
hfc                      | Disciplina de pós-graduação · UFMS | História e Filosofia da Ciência
hfc-graduacao            | Disciplina de graduação · UFMS     | História e Filosofia da Ciência
estatistica-ecologia     | Disciplina de pós-graduação · UNESP | Estatística aplicada à ecologia usando o R
macroevolucao            | Minicurso · IBILCE/UNESP     | Introdução à Macroevolução e Métodos Filogenéticos Comparativos
amostragem-vertebrados   | Minicurso · IBILCE/UNESP     | Técnicas de amostragem de vertebrados
")

only <- commandArgs(trailingOnly = TRUE)
if (length(setdiff(only, cards$id)))
  stop("Unknown card: ", paste(setdiff(only, cards$id), collapse = ", "))
if (length(only)) cards <- cards[cards$id %in% only, ]

# pagedown serves the page's own folder, so the logos are copied next to it.
work <- tempfile("cards")
dir.create(work)
invisible(file.copy(file.path("assets", c("logo-horizontal.png", "logo-full.png")), work))
css <- "
  body { margin: 0; }
  .card { box-sizing: border-box; width: 1200px; height: 630px; padding: 0 80px;
          display: flex; align-items: center; gap: 60px; background: #faf7f0;
          border-bottom: 18px solid #1c6e8c; color: #1f3a45;
          font-family: Inter, -apple-system, 'Segoe UI', 'Helvetica Neue', Arial, sans-serif; }
  .text { flex: 1; }
  .eyebrow { font-size: 32px; font-weight: 500; color: #1c6e8c; margin-bottom: 22px; }
  .title { font-size: 92px; font-weight: 700; line-height: 1.1; letter-spacing: -.02em; }
  .title.long { font-size: 62px; line-height: 1.18; }
  .url { font-size: 30px; color: #5c6772; margin-top: 34px; }
  /* Only the drawing of the logo; the lab name is in the text. */
  .mark { width: 310px; height: 530px; background: url(logo-full.png) -265px -62px / 885px; }
  .lab { justify-content: center; }
  .lab img { width: 880px; }"

out <- "assets/images/social"
dir.create(out, showWarnings = FALSE, recursive = TRUE)
for (i in seq_len(nrow(cards))) {
  card <- cards[i, ]
  body <- if (card$id == "lab") {
    '<div class="card lab"><img src="logo-horizontal.png"></div>'
  } else {
    sprintf(paste0('<div class="card"><div class="text"><div class="eyebrow">%s</div>',
                   '<div class="title%s">%s</div><div class="url">provetelab.org</div></div>',
                   '<div class="mark"></div></div>'),
            card$eyebrow, if (nchar(card$title) > 16) " long" else "", card$title)
  }
  html <- file.path(work, paste0(card$id, ".html"))
  writeLines(enc2utf8(paste0('<!DOCTYPE html><meta charset="utf-8"><style>', css,
                             "</style>", body)), html, useBytes = TRUE)
  pagedown::chrome_print(html, file.path(out, paste0(card$id, ".png")), format = "png",
                         selector = ".card", scale = 1, wait = 0.5,
                         extra_args = c("--disable-gpu", "--no-sandbox"))
}
