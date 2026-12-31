# =============================================================================
# 📄 Figures for "Eco-evolutionary dynamics in metacommunities" (1 Sept 2020)
#
# Purpose: redraw, from first principles, the figures that the original slides
#          borrowed from closed-licence books and papers. Nothing here is
#          digitised from a published figure: each panel is simulated, computed
#          from a formula, or a new schematic of the same idea. The one set of
#          published numbers (section 8) is typed from a table and cited there.
# Inputs:  silhouettes/*.png (PhyloPic; credited on the slides that use them)
#          data/abaco-coast.gpkg (OpenStreetMap coastline, EPSG:32618; see
#          data/README.md)
# Outputs: figs/*.png, next to this script (committed; CI does not run this)
# Run:     Rscript talks/2020-eco-evolutionary-dynamics/figures.R  (repo root)
# =============================================================================

library(ggplot2)
library(patchwork)

# ⚙️ Settings ----
# =============================================================================
base_dir <- "talks/2020-eco-evolutionary-dynamics"
out_dir  <- file.path(base_dir, "figs")
seed     <- 2020   # year of the talk; every simulation below uses it

teal <- "#1c6e8c"; dark <- "#144f64"; rust <- "#b5541c"
gold <- "#c99a2e"; moss <- "#5b7f3a"; ink <- "#2d3748"; pale <- "#e3dccd"
soft <- "#f3eee3"

theme_set(
  theme_classic(base_size = 18) +
    theme(text = element_text(colour = ink),
          axis.text = element_text(colour = ink),
          plot.title = element_text(size = 18, face = "bold", colour = dark),
          strip.background = element_blank(),
          strip.text = element_text(face = "bold", colour = dark, size = 17),
          legend.text = element_text(size = 16))
)
no_ticks <- theme(axis.text = element_blank(), axis.ticks = element_blank())
save_fig <- function(name, plot, w, h) {
  ggsave(file.path(out_dir, paste0(name, ".png")), plot, width = w, height = h,
         dpi = 170, device = ragg::agg_png, bg = "white")
}
# Box-and-arrow schematics share these two pieces
boxes <- function(d, w, h, size = 5.6) {
  list(geom_rect(data = d, aes(xmin = x - w / 2, xmax = x + w / 2,
                               ymin = y - h / 2, ymax = y + h / 2, fill = fill),
                 colour = NA),
       geom_text(data = d, aes(x, y, label = lab, colour = txt), size = size,
                 fontface = "bold", lineheight = 0.95),
       scale_fill_identity(), scale_colour_identity(), theme_void())
}
arrow_to <- function(d, colour = ink, linewidth = 1.1, ...) {
  geom_segment(data = d, aes(x = x, y = y, xend = xend, yend = yend),
               colour = colour, linewidth = linewidth, ...,
               arrow = arrow(length = unit(0.16, "in"), type = "closed"))
}
# Silhouettes come as black shapes on transparency; recolour, keep the alpha
silhouette <- function(name, colour) {
  a <- png::readPNG(file.path(base_dir, "silhouettes", paste0(name, ".png")))
  alpha <- if (dim(a)[3] %in% c(2, 4)) a[, , dim(a)[3]] else 1 - a[, , 1]
  rgb_in <- grDevices::col2rgb(colour) / 255
  array(c(rep(rgb_in, each = length(alpha)), alpha), c(dim(alpha), 4))
}
put <- function(img, x, y, width) {   # needs coord_equal()
  h <- width * dim(img)[1] / dim(img)[2]
  annotation_raster(img, x - width / 2, x + width / 2, y - h / 2, y + h / 2,
                    interpolate = TRUE)
}
set.seed(seed)

# 1️⃣ From traits to community dynamics ----
# =============================================================================
tr <- data.frame(x = 0, y = 3:1, lab = c("Trait A", "Trait B", "Trait C"), fill = teal, txt = "white")
vr <- data.frame(x = 4.2, y = 3:1, lab = c("Growth", "Survival", "Reproduction"), fill = dark, txt = "white")
fc <- data.frame(x = c(7.8, 7.8), y = c(2, -0.4), lab = c("Fitness", "Community\ndynamics"), fill = rust, txt = "white")
tv <- expand.grid(y = 1:3, yend = 1:3); tv$x <- 0.95; tv$xend <- 3.15
save_fig("traits-to-community",
  ggplot() +
    annotate("rect", xmin = 1.75, xmax = 2.35, ymin = 0.4, ymax = 3.6, fill = gold, alpha = 0.45) +
    annotate("text", x = 2.05, y = 3.95, label = "Environment", fontface = "bold.italic", colour = ink, size = 5.6) +
    arrow_to(tv, linewidth = 0.6, colour = "grey45") +
    arrow_to(data.frame(x = 5.25, y = 1:3, xend = 6.85, yend = c(1.75, 2, 2.25)), linewidth = 1.4) +
    arrow_to(data.frame(x = 7.8, y = 1.6, xend = 7.8, yend = 0.08), linewidth = 1.4) +
    arrow_to(data.frame(x = 0, y = -0.4, xend = 6.75, yend = -0.4), linewidth = 1, linetype = "22", colour = rust) +
    annotate("segment", x = 0, xend = 0, y = 0.62, yend = -0.4, colour = rust, linewidth = 1, linetype = "22") +
    annotate("text", x = 3.3, y = -0.72, label = "the shortcut we usually assume", colour = rust, fontface = "italic", size = 5.4) +
    boxes(rbind(tr, vr, fc), 1.95, 0.74) + xlim(-1.05, 8.9) + ylim(-0.95, 4.15), 9.6, 5)

# 2️⃣ Hardy-Weinberg: the null model ----
# =============================================================================
p <- seq(0, 1, 0.005)
hw <- data.frame(p = rep(p, 3), f = c(p^2, 2 * p * (1 - p), (1 - p)^2),
                 g = factor(rep(c("AA", "Aa", "aa"), each = length(p)), c("AA", "Aa", "aa")))
save_fig("hardy-weinberg",
  ggplot(hw, aes(p, f, colour = g)) + geom_line(linewidth = 1.7) +
    annotate("text", x = c(0.93, 0.5, 0.07), y = c(0.72, 0.55, 0.72), size = 6,
             label = c("p^2", "2*p*q", "q^2"), parse = TRUE, colour = c(teal, gold, rust)) +
    scale_colour_manual(values = c(teal, gold, rust), name = "Genotype") +
    labs(x = "Frequency of allele A (p)", y = "Genotype frequency") +
    theme(legend.position = "top"), 6.8, 5.2)

# 3️⃣ What each mechanism does to populations ----
# =============================================================================
# Six populations under one mechanism at a time (Wright-Fisher sampling, plus
# selection, migration or mutation where the panel says so).
mechanism <- function(label, p0, n = 100, s = 0, m = 0, mu = 0, gens = 100) {
  p <- p0; out <- vector("list", gens + 1); out[[1]] <- p
  for (i in seq_len(gens)) {
    p <- p * (1 + s) / (1 + s * p)          # haploid selection for the allele
    p <- (1 - m) * p + m * mean(p)          # migrants come from the common pool
    p <- p + mu * (1 - p)                   # one-way mutation towards the allele
    p <- rbinom(length(p), 2 * n, p) / (2 * n); out[[i + 1]] <- p
  }
  data.frame(gen = rep(0:gens, each = length(p0)), pop = factor(rep(seq_along(p0), gens + 1)),
             f = unlist(out), label = label)
}
start <- c(0.08, 0.25, 0.42, 0.58, 0.75, 0.92)
mech <- rbind(
  mechanism("Drift: populations diverge, alleles are lost", rep(0.5, 6), n = 40),
  mechanism("Selection: the favoured allele rises", pmin(start, 0.4), n = 1000, s = 0.08),
  mechanism("Gene flow: populations converge", start, n = 1000, m = 0.05),
  mechanism("Mutation: new variants, very slowly", rep(0, 6), n = 1000, mu = 2e-4))
mech$label <- factor(mech$label, unique(mech$label))
save_fig("four-mechanisms",
  ggplot(mech, aes(gen, f, colour = pop)) + geom_line(linewidth = 1.1) + facet_wrap(~label) +
    scale_colour_manual(values = c(teal, rust, gold, moss, dark, "#7a5c8e"), guide = "none") +
    scale_y_continuous(limits = c(0, 1), breaks = c(0, 0.5, 1)) +
    labs(x = "Generation", y = "Allele frequency") +
    theme(strip.text = element_text(size = 14.5), panel.spacing = unit(1.2, "lines")), 10, 6)

# 4️⃣ Drift: Wright-Fisher simulation and loss of alleles ----
# =============================================================================
wf <- function(n, gens = 50, reps = 10, p0 = 0.5) {
  do.call(rbind, lapply(seq_len(reps), function(r) {
    f <- numeric(gens + 1); f[1] <- p0
    for (i in seq_len(gens)) f[i + 1] <- rbinom(1, 2 * n, f[i]) / (2 * n)
    data.frame(gen = 0:gens, f = f, rep = factor(r), n = paste("N =", n))
  }))
}
drift <- rbind(wf(20), wf(200), wf(2000))
drift$n <- factor(drift$n, unique(drift$n))
g_drift <- ggplot(drift, aes(gen, f, group = rep, colour = rep)) +
  geom_line(linewidth = 0.8) + facet_wrap(~n) + ylim(0, 1) +
  scale_colour_manual(values = rep(c(teal, rust, gold, moss, dark), 2), guide = "none") +
  labs(x = "Generation", y = "Allele frequency", title = "Allele frequencies wander more in small populations")
# An allele at frequency p is absent from a sample of 2N copies with (1 - p)^2N
loss <- expand.grid(n = 1:25, p = c(0.01, 0.05, 0.10))
loss$pr <- (1 - loss$p)^(2 * loss$n)
g_loss <- ggplot(loss, aes(n, pr, colour = factor(p))) + geom_line(linewidth = 1.6) +
  scale_colour_manual(values = c(moss, teal, rust), name = "Initial\nfrequency") +
  scale_y_continuous(labels = scales::percent, limits = c(0, 1)) +
  labs(x = "Population size (N)", y = "P(losing the allele)", title = "Rare alleles go first (one generation)")
save_fig("drift", g_drift / g_loss, 9, 7.4)

# 5️⃣ Selection on one trait drags correlated traits ----
# =============================================================================
sel <- do.call(rbind, lapply(c(0, 0.85), function(rho) {
  z1 <- rnorm(90); z2 <- rho * z1 + sqrt(1 - rho^2) * rnorm(90)
  data.frame(z1, z2, alive = z1 > 0.6, trait = if (rho == 0) "Uncorrelated traits" else "Correlated traits")
}))
sel$trait <- factor(sel$trait, c("Uncorrelated traits", "Correlated traits"))
mn <- do.call(rbind, lapply(split(sel, sel$trait), function(d) data.frame(
  trait = d$trait[1], x = mean(d$z1), y = mean(d$z2), xend = mean(d$z1[d$alive]), yend = mean(d$z2[d$alive]))))
save_fig("correlated-selection",
  ggplot(sel, aes(z1, z2)) +
    annotate("rect", xmin = -Inf, xmax = 0.6, ymin = -Inf, ymax = Inf, fill = soft) +
    geom_point(aes(fill = alive), shape = 21, size = 3.2, colour = teal, stroke = 0.9) +
    arrow_to(mn, colour = rust, linewidth = 2) +
    facet_wrap(~trait) +
    scale_fill_manual(values = c("white", teal), labels = c("Die", "Survive"), name = NULL) +
    labs(x = "Trait 1 (under selection)", y = "Trait 2 (not under selection)") +
    no_ticks + theme(legend.position = "top"), 9.2, 5)

# 6️⃣ Gene flow homogenises populations ----
# =============================================================================
gf <- function(m, gens = 60, p1 = 0.9, p2 = 0.1) {
  a <- b <- numeric(gens + 1); a[1] <- p1; b[1] <- p2
  for (i in seq_len(gens)) { a[i + 1] <- (1 - m) * a[i] + m * b[i]; b[i + 1] <- (1 - m) * b[i] + m * a[i] }
  data.frame(gen = rep(0:gens, 2), f = c(a, b), pop = rep(c("Population 1", "Population 2"), each = gens + 1),
             m = paste("m =", format(m, nsmall = 2)))
}
gflow <- rbind(gf(0.01), gf(0.05))
save_fig("gene-flow",
  ggplot(gflow, aes(gen, f, colour = pop)) + geom_line(linewidth = 1.8) + facet_wrap(~m) +
    scale_colour_manual(values = c(rust, teal), name = NULL) + ylim(0, 1) +
    labs(x = "Generation", y = "Allele frequency") + theme(legend.position = "top"), 8.4, 4.8)

# 7️⃣ Genotype to phenotype ----
# =============================================================================
gp <- function(from, to, title) {
  e <- data.frame(x = 0.12, y = from, xend = 0.86, yend = to)
  ggplot() + arrow_to(e, linewidth = 0.8, colour = "grey35") +
    geom_point(aes(0, 1:4), size = 9, colour = c(teal, moss, gold, rust)) +
    geom_point(aes(1, sort(unique(to))), size = 9, shape = 15, colour = dark) +
    annotate("text", x = c(0, 1), y = 4.75, label = c("gene", "trait"), size = 5.6, fontface = "italic", colour = ink) +
    ggtitle(title) + xlim(-0.15, 1.15) + ylim(0.6, 4.95) + theme_void(base_size = 18) +
    theme(plot.title = element_text(face = "bold", colour = dark, hjust = 0.5, size = 17))
}
all4 <- expand.grid(a = 1:4, b = 1:4)
pl <- ggplot() + arrow_to(data.frame(x = 0.12, y = 2.5, xend = 0.86, yend = 1:4), linewidth = 0.8, colour = "grey35") +
  geom_point(aes(0, 2.5), size = 9, colour = teal) + geom_point(aes(1, 1:4), size = 9, shape = 15, colour = dark) +
  annotate("text", x = c(0, 1), y = 4.75, label = c("gene", "trait"), size = 5.6, fontface = "italic", colour = ink) +
  ggtitle("Pleiotropy") + xlim(-0.15, 1.15) + ylim(0.6, 4.95) + theme_void(base_size = 18) +
  theme(plot.title = element_text(face = "bold", colour = dark, hjust = 0.5, size = 17))
save_fig("gene-to-trait",
  (gp(1:4, 1:4, "One gene, one trait") | gp(1:4, rep(2.5, 4), "Polygenic trait")) /
    (pl | gp(all4$a, all4$b, "Both at once")) & theme(plot.margin = margin(6, 16, 6, 16)), 7.4, 6.6)

# Many loci plus environmental noise give a continuous trait (additive, p = 0.5)
loci <- do.call(rbind, lapply(c(1, 4, 10), function(L) do.call(rbind, lapply(c(0.15, 0.6), function(se) {
  k <- 0:(2 * L); g <- (k - L) / sqrt(L / 2)      # genotypic values, unit variance
  x <- seq(-4, 4, 0.02)
  data.frame(x, d = colSums(dbinom(k, 2 * L, 0.5) * t(outer(x, g, function(a, b) dnorm(a, b, se)))),
             L = paste(L, ifelse(L == 1, "locus", "loci")), se = ifelse(se < 0.3, "Little environmental variance", "More environmental variance"))
}))))
loci$L <- factor(loci$L, unique(loci$L))
save_fig("loci-to-continuous",
  ggplot(loci, aes(x, d)) + geom_area(fill = teal, alpha = 0.25) + geom_line(colour = teal, linewidth = 1.3) +
    facet_grid(L ~ se, scales = "free_y") + labs(x = "Trait value", y = "Frequency") + no_ticks, 8, 6.2)

# Three modes of selection: before, survival function, after
z <- seq(-3.5, 3.5, 0.02); f0 <- dnorm(z)
w <- list(Directional = plogis(1.6 * z), Stabilizing = exp(-z^2 / 0.8), Disruptive = 1 - 0.9 * exp(-z^2 / 1.2))
modes <- do.call(rbind, lapply(names(w), function(m) rbind(
  data.frame(z, v = f0 / max(f0), row = "Before", m), data.frame(z, v = w[[m]], row = "Survival", m),
  data.frame(z, v = f0 * w[[m]] / max(f0), row = "After", m))))
modes$m <- factor(modes$m, names(w)); modes$row <- factor(modes$row, c("Before", "Survival", "After"))
save_fig("selection-modes",
  ggplot(modes, aes(z, v)) +
    geom_area(data = subset(modes, row != "Survival"), aes(fill = row), alpha = 0.55) +
    geom_line(data = subset(modes, row == "Survival"), colour = rust, linewidth = 1.7) +
    facet_grid(row ~ m, switch = "y") + scale_fill_manual(values = c(Before = teal, After = dark), guide = "none") +
    labs(x = "Trait value", y = NULL) + no_ticks + theme(strip.placement = "outside"), 8.6, 6.2)

# Adaptive landscape: two peaks of unequal height (arbitrary surface)
gx <- seq(-3, 3, length.out = 70)
surf <- outer(gx, gx, function(a, b) exp(-((a + 1.2)^2 + (b + 0.6)^2) / 0.9) +
                0.75 * exp(-((a - 1.3)^2 + (b - 0.8)^2) / 0.8) + 0.12 * exp(-(a^2 + b^2) / 6))
zf <- (surf[-1, -1] + surf[-1, -70] + surf[-70, -1] + surf[-70, -70]) / 4
ragg::agg_png(file.path(out_dir, "adaptive-landscape.png"), 8, 6.2, units = "in", res = 170, background = "white")
par(mar = c(0.5, 1, 0, 0), col.lab = ink, cex.lab = 1.5)
persp(gx, gx, surf, theta = 28, phi = 28, expand = 0.62, border = "#ffffff55", box = TRUE, ticktype = "simple",
      col = hcl.colors(60, "YlGnBu", rev = TRUE)[cut(zf, 60)], xlab = "Trait 1", ylab = "Trait 2", zlab = "Mean fitness")
invisible(dev.off())

# Pupfish: the shape described in the abstract of Martin & Wainwright 2013,
# a local peak and a higher region separated by a valley (arbitrary surface)
pf <- outer(gx, gx, function(a, b) 0.06 + 0.42 * exp(-((a + 1.35)^2 + (b + 0.9)^2) / 0.85) +
              0.95 * exp(-((a - 1.3)^2 + (b - 0.9)^2) / 1.1))
pz <- (pf[-1, -1] + pf[-1, -70] + pf[-70, -1] + pf[-70, -70]) / 4
ragg::agg_png(file.path(out_dir, "pupfish-landscape.png"), 8, 6.2, units = "in", res = 170, background = "white")
par(mar = c(0.5, 1, 0, 0), col.lab = ink, cex.lab = 1.5)
view <- persp(gx, gx, pf, theta = -28, phi = 24, expand = 0.62, zlim = c(0, 1.25), border = "#ffffff55", ticktype = "simple",
              col = hcl.colors(60, "YlGnBu", rev = TRUE)[cut(pz, 60)], xlab = "Jaw shape", ylab = "Other traits", zlab = "Fitness")
tag <- function(x, y, z, lab) { q <- trans3d(x, y, z, view); text(q$x, q$y, lab, cex = 1.45, font = 2, col = ink) }
tag(-1.35, -0.9, 0.68, "Generalist:\nlocal peak"); tag(1.3, 0.9, 1.2, "Trophic specialist:\nhigher fitness"); tag(-0.05, -0.5, 0.2, "valley")
invisible(dev.off())

# 8️⃣ Ecological and evolutionary rates in a copepod ----
# =============================================================================
# Published numbers: Table 2 of Hairston et al. (2005, Ecology Letters 8:1114),
# Onychodiaptomus sanguineus, Bullhead Pond. Typed from the table on the
# original slide; the means of |rate| below reproduce its last row (3.1, 0.8).
hz <- data.frame(int = c("1979–81", "1981–82", "1982–83", "1983–84", "1984–85", "1985–86", "1986–87"),
                 eco = c(-2.5, 3.7, 2.7, 0.5, -1.4, -4.5, 6.3), evo = c(-1.1, 1.3, 0.6, -0.2, -0.9, 1.3, -0.5))
stopifnot(round(mean(abs(hz$eco)), 1) == 3.1, round(mean(abs(hz$evo)), 1) == 0.8)
hzl <- data.frame(int = rep(hz$int, 2), v = c(hz$eco, hz$evo), k = rep(c("Ecological", "Evolutionary"), each = 7))
save_fig("copepod-rates",
  ggplot(hzl, aes(int, v, fill = k)) + geom_col(position = position_dodge(0.75), width = 0.7) +
    geom_hline(yintercept = 0, colour = ink) + scale_fill_manual(values = c(teal, rust), name = NULL) +
    labs(x = NULL, y = "Rate of change") +
    theme(legend.position = "top", axis.text.x = element_text(size = 13)), 8.2, 4.9)

# 9️⃣ Quantitative genetics and the eco-evo ladder ----
# =============================================================================
qg <- data.frame(x = c(0, 4, 2, 0, 2.6, 5.4), y = c(4, 4, 2.6, 0.7, 0.7, 0.7),
                 lab = c("Genotype", "Environment", "Phenotype", "Natural\nselection", "Genetic\nvariation", "Phenotypic\nevolution"),
                 fill = c(moss, moss, teal, dark, dark, rust), txt = "white")
save_fig("quantitative-genetics",
  ggplot() + arrow_to(data.frame(x = c(0.3, 3.7), y = 3.55, xend = c(1.5, 2.5), yend = 3.08)) +
    arrow_to(data.frame(x = 3.55, y = 0.7, xend = 4.42, yend = 0.7), linewidth = 1.6) +
    annotate("text", x = 1.3, y = 0.7, label = "×", size = 11, colour = ink) +
    annotate("segment", x = 2.2, xend = 2.55, y = 2.15, yend = 1.2, linetype = "22", linewidth = 1, colour = ink) +
    annotate("text", x = 2.75, y = 1.68, hjust = 0, size = 5.4, colour = ink, fontface = "italic",
             label = "how much is due to genes?") +
    boxes(qg, 1.9, 0.86) + xlim(-1.1, 6.5) + ylim(0.1, 4.55), 8, 5)

lev <- data.frame(x = 0, y = 5:1, lab = c("Genes", "Phenotypes", "Population dynamics", "Community structure", "Ecosystem function"),
                  fill = c(moss, teal, dark, dark, dark), txt = "white")
arc <- function(from, to, colour, curv) geom_curve(
  data = data.frame(x = 1.32, y = from, xend = 1.32, yend = to), aes(x = x, y = y, xend = xend, yend = yend),
  curvature = curv, colour = colour, linewidth = 1.2, arrow = arrow(length = unit(0.15, "in"), type = "closed"))
arcl <- function(from, to, colour, curv) geom_curve(
  data = data.frame(x = -1.32, y = from, xend = -1.32, yend = to), aes(x = x, y = y, xend = xend, yend = yend),
  curvature = curv, colour = colour, linewidth = 1.2, arrow = arrow(length = unit(0.15, "in"), type = "closed"))
save_fig("eco-evo-ladder",
  ggplot() + arc(5, 4.1, ink, -0.5) + arc(3.95, 3.05, rust, -0.5) + arc(3.95, 2.05, rust, -0.5) + arc(3.95, 1.05, rust, -0.5) +
    arcl(4.1, 5, ink, -0.5) + arcl(3.05, 3.95, teal, -0.5) + arcl(2.05, 3.95, teal, -0.5) + arcl(1.05, 3.95, teal, -0.5) +
    annotate("text", x = 3.15, y = 1.2, label = "evo → eco", colour = rust, fontface = "bold", size = 6.2) +
    annotate("text", x = -3.15, y = 1.2, label = "eco → evo", colour = teal, fontface = "bold", size = 6.2) +
    boxes(lev, 2.6, 0.62) + coord_cartesian(xlim = c(-3.9, 3.9), ylim = c(0.6, 5.4), clip = "off"), 7.6, 6)

# 🔟 Anolis experiments on Bahamian islands ----
# =============================================================================
anolis <- function(col) silhouette("anolis-sagrei", col)
leio <- silhouette("leiocephalus-carinatus", rust)
island <- function(x, y, r, fill = "#efe3c2") {
  t <- seq(0, 2 * pi, length.out = 80); geom_polygon(aes(x, y), data.frame(x = x + r * cos(t), y = y + 0.62 * r * sin(t)), fill = fill, colour = gold)
}
stems <- function(x, y, h, n, spread) { # vegetation: trunks with round crowns
  xs <- x + seq(-spread, spread, length.out = n)
  list(annotate("segment", x = xs, xend = xs, y = y, yend = y + h, colour = "#7a5c3a", linewidth = if (h > 1) 2.6 else 1),
       annotate("point", x = xs, y = y + h, size = if (h > 1) 17 else 5, colour = moss))
}
ix <- rep(c(7.4, 9.7, 12.0, 14.3), 2)[1:7]; iy <- c(rep(3.6, 4), rep(1.1, 3)) ; ix[5:7] <- c(8.55, 10.85, 13.15)
p_founder <- ggplot() + annotate("rect", xmin = -0.6, xmax = 15.6, ymin = -0.3, ymax = 5.9, fill = "#e4eff3") +
  island(2.2, 2.4, 2.35)
p_founder <- p_founder + stems(2.2, 2.55, 1.75, 4, 1.35) + put(anolis(ink), 2.2, 1.75, 2.3)
for (i in 1:7) p_founder <- p_founder + island(ix[i], iy[i], 1.02) + stems(ix[i], iy[i] + 0.12, 0.42, 4, 0.55)
for (i in 1:7) p_founder <- p_founder + put(anolis(ink), ix[i], iy[i] - 0.2, 1.25)
save_fig("anolis-founders",
  p_founder + arrow_to(data.frame(x = 4.75, y = 2.4, xend = 6.1, yend = 2.4), linewidth = 2.2, colour = rust) +
    annotate("text", x = 2.2, y = 5.45, label = "Source island: forest", fontface = "bold", colour = dark, size = 6.2) +
    annotate("text", x = 10.85, y = 5.45, label = "Seven founder islands: scrub", fontface = "bold", colour = dark, size = 6.2) +
    coord_equal(expand = FALSE) + theme_void(), 11, 4.25)

# Map: where the source island is. Coastline from OpenStreetMap, in UTM 18N
coast <- sf::st_read(file.path(base_dir, "data", "abaco-coast.gpkg"), quiet = TRUE)
stopifnot(sf::st_crs(coast)$epsg == 32618, sum(coast$name %in% "Iron Cay") == 1)
iron <- sf::st_coordinates(sf::st_centroid(sf::st_geometry(coast[coast$name %in% "Iron Cay", ])))
win <- c(iron[1] - 17000, iron[1] + 11000, iron[2] - 15000, iron[2] + 13000)   # metres
sea <- theme_void(base_size = 18) + theme(panel.background = element_rect(fill = "#d6e8ee", colour = ink, linewidth = 0.8),
                                          plot.title = element_text(face = "bold", colour = dark, size = 17, margin = margin(b = 5)))
g_zoom <- ggplot(coast) + geom_sf(aes(fill = name %in% "Iron Cay"), colour = NA) +
  scale_fill_manual(values = c("#b9ad8c", rust), guide = "none") +
  annotate("point", x = iron[1], y = iron[2], shape = 21, size = 11, colour = rust, stroke = 1.6) +
  annotate("text", x = iron[1] + 1700, y = iron[2] + 2600, label = "Iron Cay", colour = rust, fontface = "bold", size = 6.5) +
  annotate("text", x = iron[1] - 11500, y = iron[2] - 6500, label = "Great\nAbaco", colour = ink, fontface = "italic", size = 6, lineheight = 0.9) +
  annotate("segment", x = win[2] - 6500, xend = win[2] - 1500, y = win[3] + 1500, yend = win[3] + 1500, colour = ink, linewidth = 1.6) +
  annotate("text", x = win[2] - 4000, y = win[3] + 2600, label = "5 km", colour = ink, size = 5) +
  coord_sf(xlim = win[1:2], ylim = win[3:4], expand = FALSE, datum = NA) + sea
near <- ggplot2::map_data("world", region = c("USA", "Bahamas", "Cuba"))
g_region <- ggplot(near, aes(long, lat)) + geom_polygon(aes(group = group), fill = "#b9ad8c") +
  annotate("point", x = -77.0414, y = 26.4232, shape = 22, size = 7, colour = rust, stroke = 1.8) +
  annotate("text", x = c(-81.4, -76.6), y = c(27.6, 25.2), label = c("Florida", "Bahamas"), size = 4.6, fontface = "italic", colour = ink, hjust = c(0.5, 0)) +
  coord_quickmap(xlim = c(-83, -73.4), ylim = c(22.6, 29), expand = FALSE) + sea
save_fig("iron-cay-map", g_zoom + inset_element(g_region, 0.005, 0.66, 0.5, 0.995, align_to = "panel"), 6, 6)

p_pred <- ggplot() + annotate("rect", xmin = -0.6, xmax = 15.6, ymin = -0.9, ymax = 4.6, fill = "#e4eff3")
for (i in 1:7) for (k in 1:2) {
  x <- 0.75 + (i - 1) * 2.25; y <- c(2.75, 0.2)[k]
  p_pred <- p_pred + island(x, y, 1.0) + stems(x, y + 0.1, 0.75, 3, 0.5)
  p_pred <- p_pred + if (k == 1) list(put(anolis(ink), x, y + 0.5, 0.95), put(leio, x, y - 0.22, 1.25)) else put(anolis(ink), x, y - 0.18, 0.95)
}
save_fig("anolis-predator",
  p_pred + annotate("text", x = -0.3, y = 4.2, hjust = 0, label = "Predator introduced (7 islands): A. sagrei moves up", fontface = "bold", colour = rust, size = 6) +
    annotate("text", x = -0.3, y = 1.5, hjust = 0, label = "Control (7 islands)", fontface = "bold", colour = dark, size = 6) +
    coord_equal(expand = FALSE) + theme_void(), 11, 3.75)

# Decomposing a response X into its drivers (after the idea of Ellner et al. 2011)
el <- data.frame(x = c(0, 0, 3.4, 6.8), y = c(3, 1, 2, 2), lab = c("Evolution", "Environment", "Trait z", "Response X\n(community,\necosystem)"),
                 fill = c(rust, moss, teal, dark), txt = "white")
save_fig("ellner-paths",
  ggplot() + arrow_to(data.frame(x = c(1.12, 1.12), y = c(2.9, 1.15), xend = c(2.3, 2.3), yend = c(2.25, 1.8)), linewidth = 1.4) +
    arrow_to(data.frame(x = 4.5, y = 2, xend = 5.65, yend = 2), linewidth = 1.4) +
    geom_curve(aes(x = 1.12, y = 0.85, xend = 6.6, yend = 1.4), curvature = 0.28, linewidth = 1.4, colour = ink,
               arrow = arrow(length = unit(0.16, "in"), type = "closed")) +
    annotate("text", x = c(1.95, 1.6), y = c(2.95, 1.75), hjust = c(0, 1), size = 5.2, fontface = "italic", colour = ink,
             label = c("heritable change", "plasticity, demography")) +
    boxes(el, 2.15, 0.95) + coord_cartesian(xlim = c(-1.15, 8), ylim = c(-0.1, 3.6)), 8.4, 4.3)

# 1️⃣1️⃣ Metacommunities ----
# =============================================================================
mc <- data.frame(x = c(0, 0, 0, 5), y = c(3, 2, 1, 2), lab = c("Species dispersal", "Gene flow", "Local adaptation", "Trait\nresponses"),
                 fill = c(teal, teal, teal, rust), txt = "white")
save_fig("evolving-metacommunity",
  ggplot() + arrow_to(data.frame(x = 1.5, y = 3:1, xend = 3.6, yend = c(2.25, 2, 1.75)), linewidth = 1.8) +
    boxes(mc, 2.7, 0.72, 6) + xlim(-1.4, 6.4) + ylim(0.55, 3.45), 7.6, 4.2)

dsp <- data.frame(d = seq(0, 10, 0.02)); dsp$v <- 0.18 * exp(-dsp$d) + (dsp$d / 2.6)^1.6 * exp(1.6 * (1 - dsp$d / 2.6))
save_fig("dispersal-trait-change",
  ggplot(dsp, aes(d, v)) + geom_area(fill = teal, alpha = 0.2) + geom_line(colour = teal, linewidth = 1.9) +
    annotate("text", x = c(0.1, 2.9, 7.6), y = c(1.24, 1.14, 0.5), hjust = c(0, 0, 0.5), size = 5.3, colour = ink, lineheight = 0.95,
             label = c("few variants\narrive", "selection has\nvariation to act on", "immigration swamps\nlocal selection")) +
    labs(x = "Dispersal", y = "Trait change due to selection") + ylim(0, 1.35) + no_ticks, 7.8, 5)

ell <- function(x0, y0, a, b, id) { t <- seq(0, 2 * pi, length.out = 120); data.frame(x = x0 + a * cos(t), y = y0 + b * sin(t), id = id) }
arch <- rbind(ell(1.5, 5, 1.35, 4.2, "PD"), ell(4.9, 7.2, 1.7, 2.1, "SS"), ell(8.2, 7.2, 1.6, 2.1, "ME"), ell(6.2, 2.7, 3.7, 1.7, "NT"))
save_fig("archetypes",
  ggplot(arch, aes(x, y)) + geom_polygon(aes(fill = id, group = id), alpha = 0.32, colour = ink, linewidth = 0.8) +
    annotate("text", x = c(1.5, 4.9, 8.2, 6.2), y = c(5.6, 7.2, 7.2, 2.7), size = 5.6, fontface = "bold", colour = ink, lineheight = 0.95,
             label = c("Patch\ndynamics\nor evolving\nmeta-\ncommunity", "Species\nsorting", "Mass\neffects", "Neutral theory")) +
    scale_fill_manual(values = c(PD = rust, SS = teal, ME = moss, NT = gold), guide = "none") +
    labs(x = "Connectivity, dispersal  →", y = "Patch heterogeneity  →") + no_ticks, 7.6, 5.6)

# Monopolization: who arrives first, and how fast the resident adapts
tm <- seq(0, 10, 0.02)
fit <- function(rate) pmin(1, 0.35 + 0.65 * (1 - exp(-rate * tm)))
mono <- rbind(data.frame(t = tm, w = fit(0.12), p = "a. Slow adaptation: species sorting"),
              data.frame(t = tm, w = fit(0.9), p = "b. Fast adaptation: monopolization"))
save_fig("monopolization",
  ggplot(mono, aes(t, w)) + geom_hline(yintercept = 0.85, colour = rust, linetype = "22", linewidth = 1.2) +
    geom_line(colour = teal, linewidth = 1.9) + facet_wrap(~p) +
    geom_vline(xintercept = 4.5, colour = "grey60") +
    annotate("text", x = 4.7, y = 0.2, hjust = 0, label = "pre-adapted\nspecies arrives", size = 5.2, colour = ink, lineheight = 0.95) +
    annotate("text", x = 9.9, y = 0.92, hjust = 1, label = "its fitness here", size = 5.2, colour = rust) +
    labs(x = "Time since the first colonist", y = "Fitness of the resident") + ylim(0, 1.08) + no_ticks, 9.4, 4.6)

hub_lab <- c("Traits and\nphylogeny", "Functional\ntrait ecology", "Adaptive\nevolution", "Historical\nbiogeography",
             "Macro-\necology", "Food webs", "Ecosystem\nfunctions", "Meta-\necosystems")
an <- pi / 2 - (0:7) * pi / 4
hub <- data.frame(x = 3.3 * cos(an), y = 3.3 * sin(an), lab = hub_lab, hi = hub_lab == "Adaptive\nevolution")
save_fig("metacommunity-hub",
  ggplot(hub) + geom_segment(aes(x = 0.36 * x, y = 0.36 * y, xend = 0.67 * x, yend = 0.67 * y), linewidth = 1.6, colour = "grey55",
                             arrow = arrow(length = unit(0.13, "in"), ends = "both", type = "closed")) +
    geom_point(aes(x, y, colour = hi), size = 41) + annotate("point", x = 0, y = 0, size = 50, colour = dark) +
    geom_text(aes(x, y, label = lab), colour = "white", size = 4.3, fontface = "bold", lineheight = 0.92) +
    annotate("text", x = 0, y = 0, label = "Metacommunity\necology", colour = "white", size = 4.8, fontface = "bold") +
    scale_colour_manual(values = c(teal, rust), guide = "none") + coord_equal(xlim = c(-4.3, 4.3), ylim = c(-4.3, 4.3)) + theme_void(), 7, 7)

message(format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z", tz = "America/Campo_Grande"), " ✅ figures written to ", out_dir)
