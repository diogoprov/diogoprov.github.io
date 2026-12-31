# =============================================================================
# 📄 Figuras de "Processos neutros e baseados no nicho em comunidades"
#
# Purpose: redraw, from first principles, the niche-theory figures that the
#          original slides borrowed from closed-licence sources. Nothing here is
#          digitised: each panel is simulated, computed, or a new schematic.
#          The neutral-theory figures come from ../2018-neutral-theory/figs.
# Inputs:  vegan::mite, vegan::mite.env (real oribatid mite counts, 70 cores)
#          silhuetas/*.png (PhyloPic; sources and licences on the last slide)
# Outputs: figs/*.png, next to this script (committed; CI does not run this)
# Run:     Rscript talks/nicho-teoria-neutra/figures.R   (from the repo root)
# =============================================================================

library(ggplot2)
library(patchwork)
library(vegan)
library(grid)

# ⚙️ Settings ----
# =============================================================================
out_dir   <- "talks/nicho-teoria-neutra/figs"
seed      <- 2016   # year on the cover of the original slides
n_null    <- 2000   # randomisations of the niche-overlap null model
n_bins    <- 10     # water-content classes, 7 cores each (equal effort)
s_tokeshi <- 10     # species per simulated community
n_tokeshi <- 2000   # simulated communities per apportionment model

teal <- "#1c6e8c"; dark <- "#144f64"; rust <- "#b5541c"
gold <- "#c99a2e"; moss <- "#5b7f3a"; ink <- "#2d3748"; pale <- "#e3dccd"

theme_set(
  theme_classic(base_size = 17) +
    theme(text = element_text(colour = ink), axis.text = element_text(colour = ink),
          plot.title = element_text(size = 17, face = "bold", colour = dark),
          strip.background = element_blank(),
          strip.text = element_text(face = "bold", colour = dark, size = 16))
)
no_ticks <- theme(axis.text = element_blank(), axis.ticks = element_blank())
save_fig <- function(name, plot, w, h) {
  ggsave(file.path(out_dir, paste0(name, ".png")), plot, width = w, height = h,
         dpi = 170, device = ragg::agg_png, bg = "white")
}
# Recoloured PhyloPic silhouette centred at (x, y), fitted inside a w × h box in
# data units. `facet` restricts it to one panel of a faceted plot.
sil <- function(name, x, y, w, h, col = ink, flip = FALSE, rot = 0, facet = NULL) {
  a <- png::readPNG(file.path(dirname(out_dir), "silhuetas", paste0(name, ".png")))[, , 4]
  if (flip) a <- a[, ncol(a):1]
  rgb_col <- col2rgb(col) / 255
  img <- array(c(rep(rgb_col, each = length(a)), a), c(dim(a), 4))
  g <- grobTree(grobTree(rasterGrob(img), vp = viewport(angle = rot)))   # outer tree: ggplot overwrites its viewport
  layer(data = if (is.null(facet)) data.frame(x = NA) else facet, stat = StatIdentity, position = PositionIdentity,
        geom = GeomCustomAnn, inherit.aes = FALSE,
        params = list(grob = g, xmin = x - w / 2, xmax = x + w / 2, ymin = y - h / 2, ymax = y + h / 2))
}
set.seed(seed)

# 1️⃣ Grinnell: geographic space and environmental space ----
# =============================================================================
# Hypothetical landscape. The niche is a box in climate space; the potential
# distribution is wherever the landscape falls inside that box.
land <- expand.grid(x = 1:60, y = 1:60)
land$temp <- 26 - .22 * land$y + 3 * sin(land$x / 9) + 2 * cos(land$y / 7)
land$rain <- 600 + 18 * land$x + 260 * sin(land$y / 11 + land$x / 25)
land$suit <- land$temp > 15 & land$temp < 21 & land$rain > 800 & land$rain < 1300
suit_cols <- scale_fill_manual(values = c(`FALSE` = pale, `TRUE` = teal), guide = "none")
save_fig("nicho-grinnell",
  (ggplot(land, aes(x, y, fill = suit)) + geom_raster() + suit_cols + coord_equal(expand = FALSE) +
     sil("mimus-polyglottos", 34, 30, 17, 17, "white") +
     labs(title = "Espaço geográfico", x = "Longitude", y = "Latitude") + no_ticks) +
  (ggplot(land, aes(temp, rain, colour = suit)) + geom_point(size = .9) +
     annotate("rect", xmin = 15, xmax = 21, ymin = 800, ymax = 1300, fill = NA, colour = rust, linewidth = 1.2) +
     annotate("text", x = 18, y = 1345, label = "nicho", colour = rust, fontface = "bold", size = 5.6, vjust = 0) +
     scale_colour_manual(values = c(`FALSE` = "#c9bfa8", `TRUE` = teal), guide = "none") +
     labs(title = "Espaço ambiental", x = "Temperatura", y = "Precipitação") + no_ticks), 9.4, 4.9)

# 2️⃣ Elton: a food web ----
# =============================================================================
fw <- data.frame(
  n = c("Troncos e folhas mortas", "Folhas vivas", "Fungos", "Minhocas", "Diplópodes", "Grilos", "Ave insetívora", "Lagarto", "Gavião", "Raposa"),
  x = c(3, 8.4, .9, 3.3, 5.9, 8.4, 3.1, 7, 3.1, 7), y = c(0, 0, 1.5, 1.5, 1.5, 1.5, 3, 3, 4.5, 4.5))
ed <- data.frame(a = c(1, 1, 1, 2, 4, 5, 5, 6, 6, 7, 8, 7, 8), b = c(3, 4, 5, 6, 7, 7, 8, 7, 8, 9, 9, 10, 10))
ed <- data.frame(x = fw$x[ed$a], y = fw$y[ed$a] + .5, xend = fw$x[ed$b], yend = fw$y[ed$b] - .66)
ed <- rbind(ed, data.frame(x = 1.5, y = 1.5, xend = 2.6, yend = 1.5))   # fungi -> earthworms, same level
save_fig("teia-trofica",
  ggplot() +
    geom_segment(data = ed, aes(x = x, y = y, xend = xend, yend = yend), colour = "#a3a7ad", linewidth = .7,
                 arrow = arrow(length = unit(.2, "cm"), type = "closed")) +
    # fallen log, drawn here
    annotate("rect", xmin = 2.1, xmax = 3.8, ymin = -.14, ymax = .2, fill = "#6b5a3a") +
    annotate("point", x = 3.8, y = .03, size = 7.4, colour = "#6b5a3a") + annotate("point", x = 3.8, y = .03, size = 5.2, colour = "#c7b48c") +
    annotate("point", x = 3.8, y = .03, size = 2, colour = "#6b5a3a") +
    sil("quercus-robur", 8.4, .06, 1.2, .82, moss) + sil("agaricus-campestris", .9, 1.55, 1, .8, gold) +
    sil("lumbricus-terrestris", 3.3, 1.55, 1.2, .72, moss) + sil("julida", 5.9, 1.55, 1.3, .8, moss) + sil("gryllus", 8.4, 1.55, 1, .86, moss) +
    sil("turdus-migratorius", 3.1, 3.05, 1.4, .86, teal) + sil("elgaria-kingii", 7, 3.05, 1.7, .8, teal) +
    sil("accipiter-cooperii", 3.1, 4.6, 1.6, 1, rust) + sil("vulpes-vulpes", 7, 4.58, 1.5, .95, rust) +
    geom_text(data = fw, aes(x, y - .53, label = n), size = 4.5, colour = ink, fontface = "bold") +
    coord_cartesian(xlim = c(.2, 9.2), ylim = c(-.65, 5.1)) + theme_void(), 8, 6)

# 3️⃣ Gause: competitive exclusion (Lotka-Volterra) ----
# =============================================================================
# Illustrative parameters, not fitted to Gause's counts: P. aurelia has the
# higher carrying capacity and competition is as strong between as within species.
lv <- function(n0, alpha, k = c(100, 64), r = c(.9, .8), days = 25, dt = .05) {
  steps <- days / dt; m <- matrix(n0, steps + 1, 2, byrow = TRUE)
  for (i in seq_len(steps)) m[i + 1, ] <- m[i, ] + dt * r * m[i, ] * (1 - (m[i, ] + alpha * rev(m[i, ])) / k)
  data.frame(dia = seq(0, days, dt), aurelia = m[, 1], caudatum = m[, 2])
}
ga <- lv(c(2, 0), 1); gc <- lv(c(0, 2), 1); gb <- lv(c(2, 2), 1)
gause <- rbind(data.frame(dia = ga$dia, n = ga$aurelia, sp = "P. aurelia", p = "Cultivadas separadamente"),
               data.frame(dia = gc$dia, n = gc$caudatum, sp = "P. caudatum", p = "Cultivadas separadamente"),
               data.frame(dia = gb$dia, n = gb$aurelia, sp = "P. aurelia", p = "Cultivadas juntas"),
               data.frame(dia = gb$dia, n = gb$caudatum, sp = "P. caudatum", p = "Cultivadas juntas"))
gause$p <- factor(gause$p, unique(gause$p))
save_fig("gause",
  ggplot(gause, aes(dia, n, colour = sp)) + geom_line(linewidth = 1.6) + facet_wrap(~p) +
    sil("paramecium-tetraurelia", 21, 86, 3, 22, teal, rot = 70) +
    sil("paramecium-tetraurelia", 21, 48, 4, 28, rust, rot = 70, facet = data.frame(p = factor(levels(gause$p)[1], levels(gause$p)))) +
    sil("paramecium-tetraurelia", 12, 20, 4, 28, rust, rot = 70, facet = data.frame(p = factor(levels(gause$p)[2], levels(gause$p)))) +
    scale_colour_manual(values = c("P. aurelia" = teal, "P. caudatum" = rust), name = NULL) +
    labs(x = "Tempo (dias)", y = "Densidade populacional") +
    theme(legend.position = "top", legend.text = element_text(face = "italic", size = 16), axis.text.y = element_blank(), axis.ticks.y = element_blank()), 8.6, 4.8)

# 4️⃣ Hutchinson: the n-dimensional niche ----
# =============================================================================
th <- seq(0, 2 * pi, length.out = 200)
circ <- function(r, sq = 1) data.frame(x = 5.6 + r * cos(th), y = 4.6 + r * sq * sin(th))
save_fig("nicho-hutchinson",
  ggplot() +
    annotate("segment", x = 0, y = 0, xend = c(9, 0, 3.6), yend = c(0, 8, 3.2), colour = ink, linewidth = 1,
             arrow = arrow(length = unit(.3, "cm"), type = "closed")) +
    geom_polygon(data = circ(2.5), aes(x, y), fill = "#cfe0e6", colour = teal, linewidth = 1) +
    geom_path(data = circ(2.5, .25), aes(x, y), colour = teal, linetype = 2) +
    geom_polygon(data = circ(1.15), aes(x, y), fill = teal) +
    annotate("text", x = 5.6, y = c(4.6, 6.4), label = c("fitness\nalto", "fitness baixo"), colour = c("white", dark),
             size = 5.2, fontface = "bold", lineheight = .9) +
    annotate("text", x = c(4.5, -.45, 1.35), y = c(-.5, 4, 1.75), angle = c(0, 90, 41.6), size = 5.2, colour = ink,
             label = c("Gradiente ambiental x", "Gradiente ambiental y", "Gradiente z")) +
    coord_equal(xlim = c(-.7, 9.2), ylim = c(-.8, 8.1)) + theme_void(), 6.4, 5.8)

# 5️⃣ Connell: fundamental and realised niches of two barnacles ----
# =============================================================================
pos <- seq(0, 10, .02)
hump <- function(c, w, h) pmax(0, h * (1 - ((pos - c) / w)^2))
bal <- hump(3, 2.3, 1); cf <- hump(5.3, 4, .62); cr <- ifelse(pos > 5.1, pmin(cf, (pos - 5.1) * 1.3), 0)
barn <- rbind(data.frame(pos, v = bal, sp = "Balanus", t = "solid", p = "Juntas: nichos realizados"),
              data.frame(pos, v = cr, sp = "Chthamalus", t = "solid", p = "Juntas: nichos realizados"),
              data.frame(pos, v = bal, sp = "Balanus", t = "dashed", p = "Sozinhas: nichos fundamentais"),
              data.frame(pos, v = cf, sp = "Chthamalus", t = "dashed", p = "Sozinhas: nichos fundamentais"),
              data.frame(pos, v = cf, sp = "Chthamalus", t = "dashed", p = "Liberação competitiva"),
              data.frame(pos, v = cr, sp = "Chthamalus", t = "solid", p = "Liberação competitiva"))
barn$p <- factor(barn$p, unique(barn$p)); barn <- subset(barn, v > 0)
rel <- data.frame(p = factor("Liberação competitiva", levels(barn$p)))
barn_curves <-
  ggplot(barn, aes(pos, v)) +
    geom_area(data = subset(barn, t == "solid"), aes(fill = sp), alpha = .22, position = "identity") +
    geom_line(aes(colour = sp, linetype = t, group = interaction(sp, t)), linewidth = 1.3) +
    geom_segment(data = rel, aes(x = 5, xend = 2.2, y = .2, yend = .2), colour = rust, linewidth = 2,
                 arrow = arrow(length = unit(.35, "cm"), type = "closed")) +
    geom_text(data = rel, aes(x = 4.6, y = .78, label = "Sem Balanus,\nChthamalus se expande"), colour = rust, size = 4.7, lineheight = .92, fontface = "bold") +
    facet_wrap(~p) + scale_linetype_identity() +
    scale_colour_manual(values = c(Balanus = "#767b84", Chthamalus = gold), aesthetics = c("colour", "fill"), name = NULL) +
    scale_x_continuous(breaks = c(1.5, 5, 8.7), labels = c("baixa", "média", "alta"), limits = c(0, 10)) +
    labs(x = "Posição na zona entremarés", y = "Taxa de crescimento") +
    theme(legend.position = "top", legend.text = element_text(face = "italic", size = 16), axis.text.y = element_blank(), axis.ticks = element_blank())
# Shore profile with both species in their realised zones; shells drawn as cones
rock <- \(x) .3 + .92 * x
shell <- function(x, r, col) {
  px <- c(-1, -.42, .42, 1) * r; py <- c(0, 1.15, 1.15, 0) * r; an <- atan(.92)
  list(annotate("polygon", x = x + px * cos(an) - py * sin(an), y = rock(x) + px * sin(an) + py * cos(an), fill = col, colour = "white", linewidth = .5),
       annotate("segment", x = x - .42 * r * cos(an) - 1.15 * r * sin(an), xend = x + .42 * r * cos(an) - 1.15 * r * sin(an),
                y = rock(x) - .42 * r * sin(an) + 1.15 * r * cos(an), yend = rock(x) + .42 * r * sin(an) + 1.15 * r * cos(an), colour = ink, linewidth = 1.2))
}
shore <- ggplot() +
  annotate("rect", xmin = 0, xmax = 10, ymin = 0, ymax = 1.9, fill = "#cfe0e6") +
  annotate("polygon", x = c(0, 0, 10, 10), y = c(0, rock(0), rock(10), 0), fill = "#cbb994") +
  annotate("segment", x = .3, xend = c(1.7, 9), y = c(1.9, 8.7), yend = c(1.9, 8.7), linetype = 2, colour = teal) +
  lapply(seq(2.3, 5.3, .75), shell, r = .42, col = "#767b84") + lapply(seq(6, 8.7, .54), shell, r = .27, col = gold) +
  annotate("text", x = .3, y = c(1.45, 9.1), label = c("maré baixa", "maré alta"), hjust = 0, colour = teal, size = 4.6) +
  sil("balanus", 1.5, 4.3, 2.4, 2.4, "#767b84") + sil("chthamalus-stellatus", 4.2, 7.1, 2.2, 2.2, gold) +
  annotate("text", x = c(5.4, 8), y = c(3.4, 5.9), label = c("Balanus", "Chthamalus"), hjust = c(0, .5), colour = c("#4b5058", "#7d5d10"), fontface = "bold.italic", size = 5) +
  coord_cartesian(xlim = c(0, 10), ylim = c(0, 10), expand = FALSE) + theme_void()
save_fig("cracas", shore + (barn_curves + theme(strip.text = element_text(size = 13.5))) + plot_layout(widths = c(1.15, 3)), 13.4, 4.7)

# 6️⃣ Resource-use curves: breadth, separation, overlap ----
# =============================================================================
# Row of drawn seeds that grow along the axis; `k` corrects the panel aspect
seeds <- function(x, y, r, k) lapply(seq_along(x), \(i) {
  t <- seq(0, 2 * pi, length.out = 60); q <- r * (.3 + .7 * i / length(x))
  annotate("polygon", x = x[i] + q * k * .42 * cos(t) , y = y + q * sin(t) * (1 - .25 * sin(t)), fill = "#8a7350")
})
g <- seq(0, 12, .02); a <- dnorm(g, 4, .8) / dnorm(0, 0, .8); b <- dnorm(g, 7, 1.5) / dnorm(0, 0, 1.5)
save_fig("curvas-recurso",
  ggplot() +
    geom_area(aes(g, pmin(a, b)), fill = pale) +
    geom_line(aes(g, a), colour = teal, linewidth = 1.5) + geom_line(aes(g, b), colour = rust, linewidth = 1.5) +
    annotate("segment", x = 4, xend = 7, y = 1.09, yend = 1.09, colour = ink, arrow = arrow(ends = "both", length = unit(.2, "cm"))) +
    annotate("text", x = 5.5, y = 1.16, label = "separação de nicho", size = 5, colour = ink) +
    annotate("segment", x = 7 - 1.5, xend = 7 + 1.5, y = .607, yend = .607, colour = rust, arrow = arrow(ends = "both", length = unit(.2, "cm"))) +
    annotate("text", x = 7, y = .5, label = "largura\nde nicho", lineheight = .92, size = 5, colour = rust) +
    annotate("segment", x = 2.6, y = .5, xend = 4.95, yend = .12, colour = ink) +
    annotate("text", x = 1.7, y = .56, label = "sobreposição\nde nicho", size = 5, colour = ink, lineheight = .92) +
    annotate("text", x = c(2.0, 9.8), y = .93, label = c("Espécie A\n(especialista)", "Espécie B\n(generalista)"), colour = c(teal, rust), size = 5, fontface = "bold", lineheight = .92) +
    seeds(seq(1, 11, 1.25), -.09, .055, 12) +
    scale_y_continuous(limits = c(-.17, 1.2)) + labs(x = "Gradiente de recursos (p. ex., tamanho da semente)", y = "Intensidade de uso") + no_ticks, 8, 5)

# 7️⃣ Null model of niche overlap (real data) ----
# =============================================================================
# Oribatid mites in 70 peat cores. Resource axis = substrate water content in
# equal-effort classes. Statistic = mean pairwise Pianka overlap. Null = RA3:
# reshuffle each species' use among classes (keeps its niche breadth).
data(mite); data(mite.env)
bin <- cut(rank(mite.env$WatrCont, ties.method = "first"), n_bins, labels = FALSE)
use <- t(rowsum(as.matrix(mite), bin))            # species × water class
pianka <- function(m) {
  z <- m / sqrt(rowSums(m^2)); o <- tcrossprod(z); mean(o[upper.tri(o)])
}
obs <- pianka(use)
nul <- replicate(n_null, pianka(t(apply(use, 1, sample))))
p_up <- (sum(nul >= obs) + 1) / (n_null + 1)
save_fig("modelo-nulo",
  ggplot(data.frame(nul), aes(nul)) + geom_histogram(bins = 35, fill = teal, colour = "white", linewidth = .2) +
    geom_vline(xintercept = quantile(nul, c(.025, .975)), linetype = 2, colour = ink) +
    geom_vline(xintercept = obs, colour = rust, linewidth = 1.4) +
    annotate("text", x = obs, y = Inf, vjust = 1.3, hjust = 1.08, label = "valor\nobservado", colour = rust, fontface = "bold", size = 5.2, lineheight = .92) +
    sil("achipteria-coleoptrata", obs - .018, n_null * .075, .026, n_null * .05, moss) +
    scale_y_continuous(expand = expansion(c(0, .08))) +
    labs(x = "Sobreposição média de Pianka", y = "Frequência (modelo nulo)"), 7.4, 5)

# 8️⃣ Niche packing ----
# =============================================================================
pack <- rbind(data.frame(p = "Comunidade pobre", x = c(.33, .68), y = c(.7, .32), a = .27, b = .25, l = c("A", "B")),
              data.frame(p = "Comunidade rica", expand.grid(x = c(.27, .73), y = seq(.1, .9, .2)), a = .19, b = .075, l = LETTERS[1:10]))
ell <- do.call(rbind, lapply(seq_len(nrow(pack)), \(i) with(pack[i, ], data.frame(p, id = i, x = x + a * cos(th), y = y + b * sin(th)))))
save_fig("empacotamento",
  ggplot(ell, aes(x, y)) + geom_polygon(aes(group = id), fill = "#cfe0e6", colour = teal, linewidth = .9) +
    geom_text(data = pack, aes(label = paste("Espécie", l)), size = 4.6, colour = dark) + facet_wrap(~p) +
    coord_cartesian(xlim = c(0, 1), ylim = c(0, 1)) + labs(x = "Alimentos dentro do hábitat", y = "Hábitat") + no_ticks +
    theme(panel.border = element_rect(fill = NA, colour = ink)), 8.6, 4.8)

curves <- function(mu, s, p) do.call(rbind, lapply(seq_along(mu), \(i) data.frame(p, id = i, g = seq(0, 20, .03), v = exp(-(seq(0, 20, .03) - mu[i])^2 / (2 * s^2)))))
cv <- rbind(curves(seq(5, 15, 2), .8, "Estado original: 6 espécies"), curves(seq(1, 19, 2), .8, "Mais recursos: 10 espécies"),
            curves(seq(5, 15, length.out = 10), .8 * (10 / 9) / 2, "Mais especialização: 10 espécies"))
cv$p <- factor(cv$p, unique(cv$p)); cv$v[cv$v < .004] <- NA   # hide flat tails only
save_fig("mais-especies",
  ggplot(cv, aes(g, v, group = id, colour = factor(id %% 5))) + geom_line(linewidth = 1.1, na.rm = TRUE) +
    facet_wrap(~p, ncol = 1) + scale_colour_manual(values = c(teal, rust, gold, moss, dark), guide = "none") +
    labs(x = "Gradiente de recursos", y = NULL) + no_ticks + theme(axis.line.y = element_blank()), 7.4, 5.6)

# 9️⃣ Character displacement (schematic) ----
# =============================================================================
bk <- seq(5, 16, .02)
cd <- rbind(data.frame(bk, v = dnorm(bk, 8.2, .7), sp = "G. fuliginosa", p = "Simpatria: bicos diferentes"),
            data.frame(bk, v = dnorm(bk, 12.4, .9), sp = "G. fortis", p = "Simpatria: bicos diferentes"),
            data.frame(bk, v = dnorm(bk, 10.3, .8), sp = "G. fortis", p = "Alopatria: só G. fortis"),
            data.frame(bk, v = dnorm(bk, 10, .8), sp = "G. fuliginosa", p = "Alopatria: só G. fuliginosa"))
cd$p <- factor(cd$p, unique(cd$p))
finch <- function(i, x, w, h, col) sil("geospiza-fuliginosa", x, .26, w, h, col, flip = x < 10, facet = data.frame(p = factor(levels(cd$p)[i], levels(cd$p))))
save_fig("deslocamento-carater",
  ggplot(cd, aes(bk, v, fill = sp)) + geom_area(position = "identity", alpha = .85) + facet_wrap(~p, ncol = 1) +
    finch(1, 6.1, 1.3, .30, moss) + finch(1, 14.9, 2.2, .52, rust) + finch(2, 13.2, 1.75, .41, rust) + finch(3, 7.2, 1.75, .41, moss) +
    scale_fill_manual(values = c("G. fuliginosa" = moss, "G. fortis" = rust), name = NULL) +
    labs(x = "Tamanho do bico", y = "Indivíduos") + no_ticks +
    theme(legend.position = "top", legend.text = element_text(face = "italic", size = 16)), 6.6, 6)

# 🔟 Anolis ecomorphs ----
# =============================================================================
crown <- do.call(rbind, lapply(1:7, \(i) data.frame(i, x = c(3, 4.6, 6.2, 3.7, 5.6, 4.6, 7)[i] + 1.5 * cos(th), y = c(7.2, 8.2, 7.3, 6.5, 6.5, 7.2, 6.7)[i] + 1.15 * sin(th))))
eco <- data.frame(l = c("Copa (gigante)", "Tronco–copa", "Galhos finos", "Tronco", "Tronco–solo", "Capim–arbusto"),
                  px = c(6.1, 5.3, 8, 5.4, 5.6, 9.2), py = c(8.7, 6.2, 6.5, 4, 1.7, 1), y = c(8.7, 7.1, 5.6, 4, 2.2, .75))
save_fig("anolis",
  ggplot() + geom_polygon(data = crown, aes(x, y, group = i), fill = "#b9cda3") +
    annotate("polygon", x = c(4, 5.2, 5.5, 6.3, 2.9, 3.7), y = c(6.7, 6.7, 1.2, .3, .3, 1.2), fill = "#8a7350") +
    annotate("segment", x = 4.8, y = 5.4, xend = 7.9, yend = 6.5, colour = "#8a7350", linewidth = 2) +
    annotate("segment", x = seq(7.4, 9, .2), xend = seq(7.3, 9.2, length.out = 9), y = .3, yend = rep(c(1.1, .85, 1.25), 3), colour = moss, linewidth = 1.3) +
    annotate("segment", x = 1.5, xend = 9.4, y = .3, yend = .3, colour = ink, linewidth = 1) +
    geom_segment(data = eco, aes(x = 10, y = y, xend = px, yend = py), colour = "#767b84", linetype = 2) +
    sil("anolis-carolinensis", 4.5, 8.5, 3.2, 2, dark) + sil("anolis-carolinensis-2", 4.6, 5.75, 2, 1.3, "white", rot = -84) +
    sil("anolis-barbouri", 7.1, 6.75, 1.7, .9, dark, rot = 18) + sil("anolis-carolinensis-2", 4.62, 3.75, 1.5, 1, "white", rot = -84) +
    sil("anolis-sagrei", 4.65, 1.6, 1.9, 1.3, "white", rot = -35) + sil("anolis-cybotes", 8.2, 1.25, 1.9, .7, dark, rot = -8) +
    geom_text(data = eco, aes(10.15, y, label = l), hjust = 0, size = 5.4, colour = dark, fontface = "bold") +
    coord_equal(xlim = c(1.3, 13.6), ylim = c(.1, 9.5)) + theme_void(), 7.4, 5.6)

# 1️⃣1️⃣ Niche apportionment models (Tokeshi) ----
# =============================================================================
apportion <- function(model) {
  x <- 1
  while (length(x) < s_tokeshi) {
    i <- switch(model,
      "Preempção de dominância" = length(x),                      # the last, smallest remainder
      "Fração aleatória"        = sample.int(length(x), 1),
      "Fração de MacArthur"     = sample.int(length(x), 1, prob = x),
      "Decaimento de dominância" = which.max(x))
    u <- if (model == "Preempção de dominância") runif(1, .5, 1) else runif(1)
    x <- c(x[-i], x[i] * u, x[i] * (1 - u))
  }
  sort(x, decreasing = TRUE)
}
mods <- c("Preempção de dominância", "Fração aleatória", "Fração de MacArthur", "Decaimento de dominância")
tk <- do.call(rbind, lapply(mods, \(m) data.frame(m, posto = seq_len(s_tokeshi), p = rowMeans(replicate(n_tokeshi, apportion(m))))))
tk$m <- factor(tk$m, mods)
even <- tapply(tk$p, tk$m, \(p) -sum(p * log(p)) / log(s_tokeshi))
strip <- do.call(rbind, lapply(split(tk, tk$m), \(d) { hi <- cumsum(d$p); cbind(d, lo = hi - d$p, hi = hi) }))
save_fig("partilha-nicho",
  (ggplot(strip) + geom_rect(aes(xmin = lo, xmax = hi, ymin = 0, ymax = 1, fill = posto), colour = "white", linewidth = .5) + facet_wrap(~m, nrow = 1, labeller = label_wrap_gen(14)) +
     scale_fill_gradient(low = dark, high = "#cfe0e6", guide = "none") + labs(y = "Nicho total\ndividido") + theme_void(base_size = 15) +
     theme(strip.text = element_text(face = "bold", colour = dark, size = 14.5, margin = margin(b = 6)), axis.title.y = element_text(colour = ink, lineheight = .95, margin = margin(r = 8)), panel.spacing = unit(1, "lines"))) /
  (ggplot(tk, aes(posto, p)) + geom_col(fill = teal, width = .75) + facet_wrap(~m, nrow = 1) +
    scale_x_continuous(breaks = c(1, 5, 10)) + labs(x = "Posto da espécie", y = "Abundância relativa média") +
    theme(strip.text = element_blank(), panel.spacing = unit(1, "lines"))) + plot_layout(heights = c(1, 3.6)), 12, 4.9)

# 1️⃣2️⃣ Timeline, in Portuguese ----
# =============================================================================
tl <- data.frame(year = c(1976, 1979, 1986, 1997, 2001, 2006), y = c(1, -1, 1, -1, 1, -1),
  lab = c("Caswell: três\nmodelos neutros", "Hubbell: distribuição de\nabundância neutra", "Hubbell & Foster:\nderivações posteriores",
          "Hubbell: primeira\napresentação completa", "Livro de\nHubbell", "Começa a\nsíntese"))
save_fig("linha-do-tempo",
  ggplot(tl, aes(year, 0)) +
    annotate("rect", xmin = c(1976, 2001, 2006), xmax = c(2001, 2006, 2016), ymin = -.13, ymax = .13, fill = c(teal, rust, moss)) +
    annotate("text", x = c(1988.5, 2003.5, 2011), y = 0, colour = "white", fontface = "bold", label = c("Formulação", "Crítica", "Síntese"), size = 5.4) +
    geom_segment(aes(xend = year, y = .13 * y, yend = .5 * y), colour = ink) +
    geom_text(aes(y = .56 * y, label = paste0(year, "\n", lab), vjust = ifelse(y > 0, 0, 1)), size = 4.9, lineheight = .95, colour = ink) +
    # True time axis: bar and events share the same scale, one tick every 5 years
    annotate("segment", x = 1976, xend = 2016, y = -1.5, yend = -1.5, colour = "#767b84") +
    annotate("segment", x = seq(1980, 2015, 5), xend = seq(1980, 2015, 5), y = -1.5, yend = -1.43, colour = "#767b84") +
    annotate("text", x = seq(1980, 2015, 5), y = -1.6, label = seq(1980, 2015, 5), size = 4.2, colour = "#59616b") +
    coord_cartesian(xlim = c(1973, 2018), ylim = c(-1.65, 1.25)) + theme_void(), 12, 4.6)

cat(format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z", tz = "America/Campo_Grande"),
    "✅ Pianka obs =", round(obs, 3), "| null 95% =", round(quantile(nul, c(.025, .975)), 3), "| p =", signif(p_up, 2),
    "| evenness:", paste(names(even), round(even, 2), collapse = "; "), "\n")
