# =============================================================================
# 📄 Figures for "The fundamentals of neutral theory" (talk, 11 April 2018)
#
# Purpose: redraw, from first principles, the figures that the original slides
#          borrowed from closed-licence sources. Nothing here is digitised from
#          a published figure: each panel is simulated, computed from a formula,
#          or a new schematic of the same idea.
# Inputs:  vegan::BCI (real tree counts, Barro Colorado Island 50-ha plot)
#          silhouettes/*.png (PhyloPic; credited on the slide that uses them)
# Outputs: figs/*.png, next to this script (committed; CI does not run this)
# Run:     Rscript talks/2018-neutral-theory/figures.R   (from the repo root)
# =============================================================================

library(ggplot2)
library(patchwork)
library(vegan)
library(ape)

# ⚙️ Settings ----
# =============================================================================
out_dir     <- "talks/2018-neutral-theory/figs"
seed        <- 2018   # year of the talk; every simulation below uses it
theta_bci   <- 50     # θ and m quoted by Hubbell (2001) for BCI; not re-fitted
m_bci       <- 0.10
n_sim_bci   <- 100    # neutral samples drawn for the BCI comparison
n_sim_rank  <- 20000  # samples per θ for the dominance-diversity curves
theta_phylo <- 100    # θ used in the original slide for the phylogeny
n_phylo     <- 400    # individuals sampled for the phylogeny

teal <- "#1c6e8c"; dark <- "#144f64"; rust <- "#b5541c"
gold <- "#c99a2e"; moss <- "#5b7f3a"; ink <- "#2d3748"; pale <- "#e3dccd"

theme_set(
  theme_classic(base_size = 17) +
    theme(text = element_text(colour = ink),
          axis.text = element_text(colour = ink),
          plot.title = element_text(size = 17, face = "bold", colour = dark),
          strip.background = element_blank(),
          strip.text = element_text(face = "bold", colour = dark, size = 16))
)
save_fig <- function(name, plot, w, h) {
  ggsave(file.path(out_dir, paste0(name, ".png")), plot, width = w, height = h,
         dpi = 170, device = ragg::agg_png, bg = "white")
}
set.seed(seed)

# 1️⃣ Coexistence: exclusion vs. stable coexistence (Lotka-Volterra) ----
# =============================================================================
# Same difference in competitive ability (K) in both panels; only the strength
# of interspecific competition (alpha) changes, i.e. the niche difference.
lv_run <- function(alpha, k1 = 100, k2 = 80, r = 0.12, steps = 600) {
  n1 <- n2 <- numeric(steps); n1[1] <- n2[1] <- 30
  for (i in 2:steps) {
    n1[i] <- n1[i - 1] + r * n1[i - 1] * (1 - (n1[i - 1] + alpha * n2[i - 1]) / k1)
    n2[i] <- n2[i - 1] + r * n2[i - 1] * (1 - (n2[i - 1] + alpha * n1[i - 1]) / k2)
  }
  data.frame(time = rep(seq_len(steps), 2), n = c(n1, n2),
             sp = rep(c("Superior competitor", "Inferior competitor"), each = steps))
}
lv <- rbind(cbind(lv_run(1.00), panel = "a. Exclusion: no niche difference"),
            cbind(lv_run(0.45), panel = "b. Coexistence: niche difference"))
save_fig("coexistence-dynamics",
  ggplot(lv, aes(time, n, colour = sp)) +
    geom_line(linewidth = 1.6) + facet_wrap(~panel) +
    scale_colour_manual(values = c(rust, teal), name = NULL) +
    labs(x = "Time", y = "Species abundance") +
    theme(legend.position = "bottom", axis.text = element_blank(),
          axis.ticks = element_blank()), 9, 4.6)

plane <- data.frame(x = c(0, 0, 1), y = c(0, 1, 1))
save_fig("coexistence-plane",
  ggplot(plane, aes(x, y)) +
    annotate("rect", xmin = 0, xmax = 1, ymin = 0, ymax = 1, fill = "white") +
    geom_polygon(fill = pale) +
    annotate("segment", x = 0, y = 0, xend = 1, yend = 1, colour = ink, linewidth = 1) +
    annotate("text", x = .30, y = .80, label = "Competitive\nexclusion", size = 6.5, colour = rust, fontface = "bold") +
    annotate("text", x = .70, y = .28, label = "Coexistence", size = 6.5, colour = teal, fontface = "bold") +
    annotate("point", x = 0, y = 0, size = 6, colour = dark) +
    annotate("text", x = .11, y = .012, label = "neutrality", hjust = 0, vjust = 0, size = 5.2, colour = dark, angle = 0) +
    coord_equal(xlim = c(-.02, 1), ylim = c(-.02, 1), expand = FALSE, clip = "off") +
    labs(x = "Stabilizing niche differences", y = "Relative fitness differences") +
    theme(axis.text = element_blank(), axis.ticks = element_blank()), 5.8, 5.6)

# 2️⃣ Timeline of neutral theories ----
# =============================================================================
tl <- data.frame(
  year = c(1976, 1979, 1986, 1997, 2001, 2006),
  y    = c(1, -1, 1, -1, 1, -1),
  lab  = c("Caswell: first paper,\nthree neutral models", "Hubbell derives\na neutral SAD",
           "Hubbell & Foster:\nfurther derivation", "Hubbell: first mature\npresentation",
           "Hubbell's book", "Synthesis\nbegins"))
save_fig("timeline",
  ggplot(tl, aes(year, 0)) +
    annotate("rect", xmin = 1976, xmax = 2001, ymin = -.13, ymax = .13, fill = teal) +
    annotate("rect", xmin = 2001, xmax = 2006, ymin = -.13, ymax = .13, fill = rust) +
    annotate("rect", xmin = 2006, xmax = 2018, ymin = -.13, ymax = .13, fill = moss) +
    annotate("text", x = c(1988.5, 2003.5, 2012), y = 0, colour = "white", fontface = "bold",
             label = c("Thesis", "Antithesis", "Synthesis"), size = c(6, 4.6, 6)) +
    geom_segment(aes(xend = year, y = .13 * y, yend = .5 * y), colour = ink) +
    geom_text(aes(y = .56 * y, label = paste0(year, "\n", lab), vjust = ifelse(y > 0, 0, 1)),
              size = 4.9, lineheight = .95, colour = ink) +
    # True time axis: bar and events share the same scale, one tick every 5 years
    annotate("segment", x = 1976, xend = 2018, y = -1.5, yend = -1.5, colour = "#767b84") +
    annotate("segment", x = seq(1980, 2015, 5), xend = seq(1980, 2015, 5), y = -1.5, yend = -1.43, colour = "#767b84") +
    annotate("text", x = seq(1980, 2015, 5), y = -1.6, label = seq(1980, 2015, 5), size = 4.2, colour = "#59616b") +
    coord_cartesian(xlim = c(1973, 2020), ylim = c(-1.65, 1.25)) + theme_void(), 12, 4.6)

# 3️⃣ Zero-sum drift on a lattice ----
# =============================================================================
side <- 6
cells <- expand.grid(x = seq_len(side), y = seq_len(side))
cells$sp <- sample(c("A", "B", "C", "D"), side^2, TRUE, c(.4, .3, .2, .1))
dead   <- 15                             # the individual that dies
parent <- which(cells$sp == "A" & seq_len(side^2) != dead)[6]
sp_col <- c(A = teal, B = gold, C = moss, D = "#8a6fa8", new = rust)
lattice <- function(title, fill_dead = NA, from = NULL, note = "") {
  d <- cells; d$sp[dead] <- fill_dead
  p <- ggplot(d, aes(x, y)) +
    geom_tile(fill = "#faf7f0", colour = "#cfc6b2") +
    geom_point(data = d[!is.na(d$sp), ], aes(fill = sp), shape = 21, size = 7, colour = "white") +
    geom_tile(data = d[dead, ], fill = NA, colour = rust, linewidth = 1.5) +
    scale_fill_manual(values = sp_col, guide = "none") +
    coord_equal(clip = "off") + labs(title = title, caption = note) + theme_void(base_size = 16) +
    theme(plot.title = element_text(face = "bold", colour = dark, hjust = .5, size = 16),
          plot.caption = element_text(hjust = .5, size = 14, colour = ink))
  if (!is.null(from)) p <- p + annotate("curve", x = from[1], y = from[2],
      xend = cells$x[dead], yend = cells$y[dead], curvature = -.3, linewidth = 1.3, colour = rust,
      arrow = arrow(length = unit(.3, "cm"), type = "closed"))
  p
}
par_xy <- unlist(cells[parent, c("x", "y")])
save_fig("drift-local",
  lattice("1. Saturated", cells$sp[dead], note = "J individuals, fixed") +
    lattice("2. One death", NA, note = "at random") +
    lattice("3a. Local birth", "A", par_xy, "probability 1 − m") +
    lattice("3b. Immigration", "D", c(7.6, 4.6), "probability m") + plot_layout(nrow = 1), 13, 4)
save_fig("drift-metacommunity",
  lattice("1. Saturated", cells$sp[dead], note = expression(J[M]~"individuals, fixed")) +
    lattice("2. One death", NA, note = "at random") +
    lattice("3a. Birth", "A", par_xy, "probability 1 − ν") +
    lattice("3b. Speciation", "new", note = "point mutation, probability ν") + plot_layout(nrow = 1), 13, 4)

# 4️⃣ Expected dominance-diversity curves for different θ ----
# =============================================================================
# Hoppe's urn draws exact samples from the Ewens distribution: individual j
# founds a new species with probability θ / (θ + j - 1), otherwise it copies a
# previous individual.
hoppe <- function(j_total, theta) {
  id <- integer(j_total); s <- 0L
  is_new <- runif(j_total) < theta / (theta + seq_len(j_total) - 1)
  copy <- ceiling(runif(j_total) * (seq_len(j_total) - 1))
  for (j in seq_len(j_total)) id[j] <- if (is_new[j]) (s <- s + 1L) else id[copy[j]]
  sort(tabulate(id, s), decreasing = TRUE)
}
rank_curves <- lapply(c(.1, 1, 3, 10), function(th) {
  total <- numeric(64)
  for (i in seq_len(n_sim_rank)) { a <- hoppe(64, th); total[seq_along(a)] <- total[seq_along(a)] + a }
  data.frame(rank = 1:64, n = total / n_sim_rank, theta = th)
}) |> do.call(what = rbind)
# Below 1e-3 the Monte Carlo mean rests on < 20 samples, so stop there
rank_curves <- subset(rank_curves, n >= 1e-3 & rank <= 35)
ends <- do.call(rbind, lapply(split(rank_curves, rank_curves$theta), tail, 1))
save_fig("theta-rank-abundance",
  ggplot(rank_curves, aes(rank, n, group = theta)) +
    geom_hline(yintercept = 1, linetype = 2, colour = ink) +
    geom_line(colour = teal, linewidth = 1.4) +
    geom_text(data = ends, aes(label = paste0("θ = ", theta)), hjust = -.1, vjust = 0, size = 5.5, colour = dark) +
    annotate("text", x = 34, y = 1.5, label = "θ → ∞", size = 5.5, colour = ink) +
    scale_y_log10(breaks = 10^(-3:1), labels = scales::label_log()) +
    coord_cartesian(xlim = c(1, 37), clip = "off") +
    labs(x = "Species rank in abundance", y = "Expected abundance (J = 64)"), 7.6, 5.4)

# 5️⃣ BCI species abundance: observed, lognormal, neutral ----
# =============================================================================
data(BCI)
bci_n <- colSums(BCI)
j_bci <- sum(bci_n)
octave <- function(a) tabulate(ceiling(log2(a)) + 1, 13)   # 1, 2, 3-4, 5-8, ...
# Exact sampling of a dispersal-limited local community (Etienne's urn):
# individual j descends from a new immigrant with probability I / (I + j - 1),
# and immigrants are themselves an Ewens sample of the metacommunity.
imm <- m_bci * (j_bci - 1) / (1 - m_bci)
neutral_sample <- function() {
  idx <- seq_len(j_bci)
  is_imm <- runif(j_bci) < imm / (imm + idx - 1)
  copy <- ceiling(runif(j_bci) * (idx - 1))
  anc <- integer(j_bci); k <- 0L
  for (j in idx) anc[j] <- if (is_imm[j]) (k <- k + 1L) else anc[copy[j]]
  fam <- tabulate(anc, k)
  a_new <- runif(k) < theta_bci / (theta_bci + seq_len(k) - 1)
  a_copy <- ceiling(runif(k) * (seq_len(k) - 1))
  sp <- integer(k); s <- 0L
  for (i in seq_len(k)) sp[i] <- if (a_new[i]) (s <- s + 1L) else sp[a_copy[i]]
  octave(tapply(fam, sp, sum))
}
sims <- replicate(n_sim_bci, neutral_sample())
pf <- prestonfit(bci_n, tiesplit = FALSE)          # truncated lognormal, Poisson error
bci <- data.frame(oct = 0:12, obs = octave(bci_n), neutral = rowMeans(sims), sdv = apply(sims, 1, sd))
bci$logn <- pf$coefficients["S0"] * exp(-(bci$oct - pf$coefficients["mode"])^2 / (2 * pf$coefficients["width"]^2))
bci <- subset(bci, oct <= 11)
lines_bci <- rbind(data.frame(oct = bci$oct, y = bci$neutral, model = "Neutral (θ = 50, m = 0.10)"),
                   data.frame(oct = bci$oct, y = bci$logn, model = "Lognormal"))
save_fig("bci-abundance",
  ggplot(bci, aes(oct)) +
    geom_col(aes(y = obs), fill = pale, colour = "#b8ad94", width = 1) +
    geom_errorbar(aes(ymin = neutral - sdv, ymax = neutral + sdv), width = .18, colour = teal) +
    geom_line(data = lines_bci, aes(y = y, colour = model, linetype = model), linewidth = 1.3) +
    geom_point(data = lines_bci, aes(y = y, colour = model), size = 2.8) +
    scale_colour_manual(values = c(rust, teal), name = NULL) +
    scale_linetype_manual(values = c(2, 1), name = NULL) +
    scale_x_continuous(breaks = 0:11, labels = c("1", "2", "4", "8", "16", "32", "64", "128", "256", "512", "1024", "2048")) +
    labs(x = "Individuals per species (upper limit of class)", y = "Number of species") +
    theme(legend.position = "top"), 8.4, 5.4)

# 6️⃣ Expected species-individual curves ----
# =============================================================================
j_seq <- unique(round(10^seq(0, 6, length.out = 200)))
si <- do.call(rbind, lapply(c(.1, 1, 10, 100), function(th) {
  data.frame(j = j_seq, s = cumsum(th / (th + 0:(1e6 - 1)))[j_seq], theta = th)
}))
save_fig("species-individual",
  ggplot(si, aes(j, s, group = theta)) + geom_line(colour = teal, linewidth = 1.4) +
    geom_text(data = subset(si, j == max(j)), aes(label = paste0("θ = ", theta)), hjust = -.1, size = 5.5, colour = dark) +
    scale_x_log10(labels = scales::label_log()) + scale_y_log10() +
    coord_cartesian(xlim = c(1, 1e6), clip = "off") +
    labs(x = "Individuals sampled", y = "Expected number of species") +
    theme(plot.margin = margin(8, 85, 8, 8)), 7.6, 5.2)

# 7️⃣ Pure drift in a large and a small community ----
# =============================================================================
# Two species, Moran process; one time unit = J deaths.
moran <- function(j, reps = 10, t_max = 100) {
  do.call(rbind, lapply(seq_len(reps), function(r) {
    n <- j / 2; freq <- numeric(t_max + 1); freq[1] <- .5
    for (t in seq_len(t_max)) {
      for (k in seq_len(j)) {
        p <- n * (j - n) / (j * (j - 1)); u <- runif(1)
        n <- n + (u < p) - (u > 1 - p)
      }
      freq[t + 1] <- n / j
    }
    data.frame(t = 0:t_max, freq, r, panel = paste("J =", j))
  }))
}
dr <- rbind(moran(500), moran(50))
dr$panel <- factor(dr$panel, c("J = 500", "J = 50"))
save_fig("drift-community-size",
  ggplot(dr, aes(t, freq, group = r)) + geom_line(colour = teal, alpha = .75, linewidth = .8) +
    facet_wrap(~panel) + scale_y_continuous(limits = c(0, 1)) +
    labs(x = "Time (units of J deaths)", y = "Frequency of species A"), 10, 4.7)

# 8️⃣ Time to fixation (exact) ----
# =============================================================================
# Birth-death chain with equal up and down probabilities; mean absorption time
# solves (I - Q) t = 1, counted in deaths.
fix_time <- do.call(rbind, lapply(c(4, 8, 16, 32, 64, 128), function(j) {
  n <- seq_len(j - 1); p <- n * (j - n) / (j * (j - 1))
  A <- diag(2 * p)
  if (j > 2) for (i in seq_len(j - 2)) { A[i, i + 1] <- -p[i]; A[i + 1, i] <- -p[i + 1] }
  data.frame(n, deaths = solve(A, rep(1, j - 1)), j)
}))
peak <- do.call(rbind, lapply(split(fix_time, fix_time$j), function(d) d[which.max(d$deaths), ]))
save_fig("time-to-fixation",
  ggplot(fix_time, aes(n, deaths, group = j)) + geom_line(colour = teal, linewidth = 1.4) +
    geom_text(data = peak, aes(label = paste("J =", j)), vjust = -.6, size = 5, colour = dark) +
    scale_y_log10(labels = scales::label_log(), limits = c(1, 3e4)) +
    labs(x = "Initial population size of the species", y = "Mean deaths to extinction\nor complete dominance"), 7.8, 5)

# 9️⃣ Neutral phylogeny under point mutation ----
# =============================================================================
# Kingman coalescent of n_phylo individuals with mutations at rate θ/2 per
# lineage; every mutation founds a species. One individual is kept per species.
tr <- rcoal(n_phylo)
root <- n_phylo + 1
muts <- rpois(nrow(tr$edge), theta_phylo / 2 * tr$edge.length)
sp <- integer(max(tr$edge)); sp[root] <- 1L; next_sp <- 1L
for (e in order(node.depth.edgelength(tr)[tr$edge[, 1]])) {
  if (muts[e] > 0) { next_sp <- next_sp + 1L; sp[tr$edge[e, 2]] <- next_sp } else sp[tr$edge[e, 2]] <- sp[tr$edge[e, 1]]
}
sp_tree <- keep.tip(tr, which(!duplicated(sp[seq_len(n_phylo)])))
ragg::agg_png(file.path(out_dir, "neutral-phylogeny.png"), 6.4, 5.6, units = "in", res = 170, background = "white")
par(mar = c(2.6, .2, .2, .2), mgp = c(1.2, .4, 0))
plot(ladderize(sp_tree), show.tip.label = FALSE, edge.color = dark, edge.width = .8)
title(xlab = "Past  →  present", col.lab = ink, cex.lab = 1.2)
invisible(dev.off())

# 🔟 Tree shape: balance and tempo ----
# =============================================================================
draw_tree <- function(txt, title, sub) {
  t4 <- read.tree(text = txt)
  plot(t4, show.tip.label = FALSE, edge.width = 5, edge.color = teal)
  mtext(title, 3, .4, cex = 1.25, font = 2, col = dark); mtext(sub, 1, .6, cex = 1.1, col = ink)
}
shape_fig <- function(file, trees, titles, subs) {
  ragg::agg_png(file.path(out_dir, file), 7, 3.4, units = "in", res = 170, background = "white")
  par(mfrow = c(1, 2), mar = c(2.2, 1.5, 2.2, 1.5))
  for (i in 1:2) draw_tree(trees[i], titles[i], subs[i])
  invisible(dev.off())
}
shape_fig("tree-balance.png", c("((a:1,b:1):1,(c:1,d:1):1);", "(((a:1,b:1):1,c:2):1,d:3);"),
          c("Balanced", "Unbalanced"), c("smaller Colless index", "larger Colless index"))
shape_fig("tree-tempo.png", c("((a:3,b:3):.5,(c:3,d:3):.5);", "((a:.6,b:.6):3,(c:.6,d:.6):3);"),
          c("γ < 0", "γ > 0"), c("early branching", "recent branching"))

# 1️⃣1️⃣ Local-regional richness: two methods, two answers ----
# =============================================================================
# Counts as shown on the original slide, from Gonçalves-Souza et al. (2013)
x <- seq(0, 1, .01)
lr <- rbind(
  data.frame(x, y = x,                method = "Traditional method", res = "Unsaturated"),
  data.frame(x, y = 1.1 * x / (.3 + x), method = "Traditional method", res = "Saturated"),
  data.frame(x, y = .5,               method = "Log-ratio method",   res = "Unsaturated"),
  data.frame(x, y = 1 - x,            method = "Log-ratio method",   res = "Saturated"))
lr$method <- factor(lr$method, unique(lr$method)); lr$res <- factor(lr$res, unique(lr$res))
lab <- data.frame(method = rep(levels(lr$method), each = 2), res = rep(levels(lr$res), 2),
                  l = c("79 (69.9%)", "34 (30.1%)", "60 (53.1%)", "53 (46.9%)"))
lab$method <- factor(lab$method, levels(lr$method)); lab$res <- factor(lab$res, levels(lr$res))
save_fig("local-regional",
  ggplot(lr, aes(x, y)) + geom_line(aes(colour = method), linewidth = 1.8, show.legend = FALSE) +
    geom_text(data = lab, aes(x = .5, y = 1.2, label = l), size = 6, colour = ink) +
    facet_grid(method ~ res) + scale_colour_manual(values = c(ink, teal)) +
    labs(x = "Regional richness", y = "Local richness (or log-ratio)") +
    theme(axis.text = element_blank(), axis.ticks = element_blank()), 7.4, 5.4)

# 1️⃣2️⃣ Selection gradients in poor and rich communities ----
# =============================================================================
# Poor: the same two species always meet, so selection is consistent.
# Rich: each individual meets different neighbours, so directions scatter.
poor <- data.frame(x = rep(c(.42, .58), 5), y = rep(seq(.1, .9, .2), each = 2), sp = rep(c("s1", "s2"), 5))
poor$dx <- ifelse(poor$sp == "s1", -.2, .2); poor$dy <- 0; poor$panel <- "Species-poor: consistent selection"
rich <- expand.grid(x = seq(.1, .9, length.out = 6), y = seq(.1, .9, length.out = 5))
rich$x <- jitter(rich$x, amount = .035); rich$y <- jitter(rich$y, amount = .035)
rich$sp <- paste0("s", sample(1:8, 30, TRUE)); ang <- runif(30, 0, 2 * pi)
rich$dx <- .1 * cos(ang); rich$dy <- .1 * sin(ang); rich$panel <- "Species-rich: scattered selection"
sel <- rbind(poor, rich); sel$panel <- factor(sel$panel, unique(sel$panel))
save_fig("selection-gradients",
  ggplot(sel, aes(x, y)) +
    geom_segment(aes(xend = x + dx, yend = y + dy), arrow = arrow(length = unit(.2, "cm"), type = "closed"), colour = ink) +
    geom_point(aes(fill = sp), shape = 21, size = 6, colour = "white", show.legend = FALSE) +
    scale_fill_manual(values = c(s1 = teal, s2 = rust, s3 = gold, s4 = moss, s5 = "#8a6fa8", s6 = "#444444", s7 = "#5fa8a0", s8 = "#c77f8b")) +
    facet_wrap(~panel) + coord_equal() + theme_void(base_size = 17) +
    theme(strip.text = element_text(face = "bold", colour = dark, size = 15, margin = margin(b = 6)),
          panel.border = element_rect(fill = NA, colour = pale, linewidth = 1), panel.spacing = unit(1, "lines")), 9, 4.9)

# 1️⃣3️⃣ Four processes, many patterns (Vellend's framework) ----
# =============================================================================
proc <- data.frame(y = c(4, 3, 2, 1) * 1.6, l = c("Selection", "Drift", "Dispersal", "Speciation"))
patt <- data.frame(y = seq(7, 1, -1), l = c("Species–area relationship", "Species abundance distribution",
  "Composition–environment", "Latitudinal gradient", "Distance decay of similarity",
  "Diversity–productivity", "Diversity–disturbance"))
save_fig("four-processes",
  ggplot() +
    geom_segment(data = proc, aes(x = 2.05, y = y, xend = 3.9, yend = 4), colour = teal, linewidth = 1, arrow = arrow(length = unit(.25, "cm"))) +
    geom_segment(data = patt, aes(x = 6.1, y = 4, xend = 7.2, yend = y), colour = teal, linewidth = 1, arrow = arrow(length = unit(.25, "cm"))) +
    annotate("rect", xmin = 4, xmax = 6, ymin = 3, ymax = 5, fill = ink) +
    annotate("text", x = 5, y = 4, label = "Community\nassembly", colour = "white", size = 6.4, fontface = "bold") +
    geom_label(data = proc, aes(1.1, y, label = l), size = 6.4, fill = "#f3eee3", colour = dark, fontface = "bold", label.padding = unit(.45, "lines")) +
    geom_text(data = patt, aes(7.3, y, label = l), hjust = 0, size = 5.8, colour = ink) +
    coord_cartesian(xlim = c(.2, 11), ylim = c(.6, 7.4)) + theme_void(), 11, 5)

# 1️⃣4️⃣ Selection, neutral and nearly neutral theories ----
# =============================================================================
# Classes and connectors follow Fig. 2 of Ohta (2002); dates, Fig. 1 of
# Bernardi (2007). Bar lengths are schematic there too: they are not estimates.
mu <- data.frame(
  row  = c(3, 3, 2, 2, 2, 1, 1, 1),
  from = c(0, .91, 0, .42, .965, 0, .34, .71),
  to   = c(.91, 1, .42, .965, 1, .34, .71, 1),
  cls  = c("deleterious", "advantageous", "deleterious", "neutral", "advantageous",
           "selected", "nearly neutral", "neutral"))
link <- data.frame(x = c(.91, .91, .42, .42, .965, .965), y = c(3, 3, 2, 2, 2, 2),
                   xend = c(.42, .965, .34, .71, .34, .71), yend = c(2, 2, 1, 1, 1, 1))
half <- .2
save_fig("mutation-schools",
  ggplot() +
    geom_segment(data = link, aes(x = x, y = y - half, xend = xend, yend = yend + half),
                 linetype = 2, colour = "#767b84") +
    geom_rect(data = mu, aes(xmin = from, xmax = to, ymin = row - half, ymax = row + half, fill = cls), colour = "white") +
    geom_text(data = subset(mu, cls != "advantageous"), aes((from + to) / 2, row, label = cls),
              colour = "white", size = 5.6, fontface = "bold") +
    annotate("text", x = 1.02, y = c(3, 2), label = "advantageous", hjust = 0, size = 4.8, colour = "#2f7fa3", fontface = "bold") +
    annotate("text", x = -.02, y = 3:1, hjust = 1, size = 5.4, colour = ink, lineheight = .95,
             label = c("Selection theory\n1918–1932", "Neutral theory\n1969–1983", "Nearly neutral\ntheory\n1972–2002")) +
    annotate("segment", x = .52, xend = .36, y = .62, yend = .62, colour = ink, arrow = arrow(length = unit(.2, "cm"))) +
    annotate("segment", x = .55, xend = .71, y = .62, yend = .62, colour = ink, arrow = arrow(length = unit(.2, "cm"))) +
    annotate("text", x = .535, y = .45, label = "depends on population size", size = 4.8, colour = ink) +
    scale_fill_manual(values = c(deleterious = "#8c2f2f", selected = dark, `nearly neutral` = rust,
                                 neutral = "#767b84", advantageous = "#4f9fc0"), guide = "none") +
    coord_cartesian(xlim = c(-.27, 1.2), ylim = c(.35, 3.25)) + theme_void(), 9.4, 4.9)

# 1️⃣5️⃣ Protocol: neutral dynamics vs. missing environment ----
# =============================================================================
# New diagram of the protocol of Diniz-Filho et al. (2012). The same two
# matrices are computed for observed abundances and for those predicted by a
# purely spatial model, then compared with a Mantel test.
box <- function(x, y, l, fill, col = "white", w = 1.5, h = .42) list(
  annotate("rect", xmin = x - w, xmax = x + w, ymin = y - h, ymax = y + h, fill = fill),
  annotate("text", x = x, y = y, label = l, colour = col, size = 5, fontface = "bold", lineheight = .95))
arr <- function(x, y, xend, yend, ends = "last") annotate("segment", x = x, y = y, xend = xend, yend = yend,
  colour = ink, linewidth = .8, arrow = arrow(length = unit(.24, "cm"), ends = ends, type = "closed"))
half_flow <- function(x0, top, fill) list(
  box(x0, 4, top, fill, w = 1.75),
  arr(x0 - .5, 3.54, x0 - 1.6, 2.82), arr(x0 + .5, 3.54, x0 + 1.6, 2.82),
  box(x0 - 1.7, 2.35, "Correlation\nbetween species", "#f3eee3", dark),
  box(x0 + 1.7, 2.35, "Moran's I\ncorrelograms", "#f3eee3", dark),
  arr(x0 + 1.7, 1.89, x0 + 1.7, 1.42),
  box(x0 + 1.7, .95, "Distance between\ncorrelograms", "#f3eee3", dark),
  annotate("segment", x = x0 - 1.7, xend = x0 - 1.7, y = 1.89, yend = .95, colour = rust, linewidth = .9),
  annotate("segment", x = x0 - 1.7, xend = x0 + .16, y = .95, yend = .95, colour = rust, linewidth = .9),
  annotate("text", x = x0 - 1.0, y = .7, label = "Mantel test", colour = rust, size = 5, fontface = "bold"))
save_fig("autocorrelation-protocol",
  ggplot() + half_flow(0, "Observed abundances\n(sites × species)", teal) +
    half_flow(8, "Abundances predicted\nby space alone", moss) +
    arr(1.8, 4, 6.2, 4) +
    annotate("text", x = 4, y = 4.22, label = "spatial model (RDA)", size = 5, colour = ink) +
    coord_cartesian(xlim = c(-3.3, 11.3), ylim = c(.45, 4.5)) + theme_void(), 12.6, 4.6)

# 1️⃣6️⃣ Habitat association across sampling scales ----
# =============================================================================
# New conceptual drawing of the idea in Garzon-Lopez et al. (2014): no data.
# Ignoring dispersal limitation (random null model) inflates the association
# relative to a null model that keeps the clumping of the species.
sc <- seq(0, 10, .05)
rise <- .12 + .62 * plogis((sc - 4.6) * .65)
gap  <- .03 + .13 * plogis((2.6 - sc) * 2) + .13 * plogis((sc - 7.4) * 2)   # wide at both ends
hab  <- data.frame(s = sc, random = rise + gap / 2, clumped = rise - gap / 2)
save_fig("habitat-association-scale",
  ggplot(hab, aes(s)) +
    geom_ribbon(aes(ymin = clumped, ymax = random), fill = pale) +
    geom_line(aes(y = random), colour = rust, linewidth = 1.4) +
    geom_line(aes(y = clumped), colour = teal, linewidth = 1.4) +
    geom_vline(xintercept = c(3.3, 5.7, 6.4), linetype = 2, colour = "#767b84") +
    annotate("text", x = c(3.2, 5.6, 6.5), y = c(.97, .97, .14), hjust = c(1, 1, 0), size = 4.6, colour = ink, lineheight = .95,
             label = c("maximum\ndispersal length", "canopy tree\npopulation size", "habitat heterogeneity\nthreshold")) +
    annotate("text", x = 10, y = .93, hjust = 1, lineheight = .95, label = "null model\nignores dispersal", colour = rust, size = 5, fontface = "bold") +
    annotate("text", x = 10, y = .47, hjust = 1, lineheight = .95, label = "null model\nkeeps clumping", colour = teal, size = 5, fontface = "bold") +
    scale_y_continuous(breaks = c(0, 1), labels = c("Low", "High"), limits = c(0, 1)) +
    coord_cartesian(clip = "off") +
    labs(x = "Sampling scale", y = "Probability of\nhabitat association") +
    theme(axis.text.x = element_blank(), axis.ticks = element_blank(), plot.margin = margin(12, 12, 6, 6)), 7.8, 5)

# 1️⃣7️⃣ Damselfly experiment: total × relative abundance ----
# =============================================================================
# The 2 × 2 design of Siepielski et al. (2010), Methods: 55 or 165 nymphs per
# cage, 73% : 27% of each species, fish predators in every cage. One silhouette
# stands for 5 nymphs, which gives whole numbers: 11 = 8 + 3 and 33 = 24 + 9.
# Symbols are those of their Fig. 1, so the drawing doubles as its key. Cage
# proportions are not to scale (they were 1.2 m high and 0.6 m in diameter).
per_icon <- 5; n_high <- 165 / per_icon; n_low <- 55 / per_icon; share_common <- .73
tank_w <- 1.85; tank_h <- 2.2; lid <- .2      # inches, = data units below
col_vesp <- dark; col_ebr <- rust
read_sil <- function(name) png::readPNG(file.path(dirname(out_dir), "silhouettes", paste0(name, ".png")))[, , 4]
nymph <- read_sil("coenagrionidae-nymph"); fish <- read_sil("lepomis-gibbosus")
draw_sil <- function(x, y, col, rot, size, a = nymph) {
  img <- array(c(rep(col2rgb(col) / 255, each = length(a)), a), c(dim(a), 4))
  # Outer tree: ggplot overwrites the viewport of the grob it receives
  g <- grid::grobTree(grid::grobTree(grid::rasterGrob(img), vp = grid::viewport(angle = rot)))
  annotation_custom(g, x - size / 2, x + size / 2, y - size / 2, y + size / 2)
}
ellipse <- function(x, y, from = 0, to = 2 * pi) {
  a <- seq(from, to, length.out = 90)
  data.frame(x = x + tank_w / 2 * cos(a), y = y + lid * sin(a))
}
# Fixed grids, so that no two nymphs overlap; species are shuffled over them
grid_high <- expand.grid(x = seq(-.75, .75, length.out = 7), y = seq(.12, 1.76, length.out = 5))[-c(1, 7), ]
grid_low  <- rbind(expand.grid(x = c(-.6, -.2, .2, .6), y = c(.35, 1.6)), data.frame(x = c(-.4, 0, .4), y = .975))
tank <- function(x, n, common, symbol) {
  body <- rbind(ellipse(x, 0, pi, 2 * pi), ellipse(x, tank_h, 0, pi))
  n_common <- round(n * share_common)
  cols <- if (common == "vesperum") c(col_vesp, col_ebr) else c(col_ebr, col_vesp)
  pos <- if (n == n_high) grid_high else grid_low
  stopifnot(nrow(pos) == n)
  c(list(geom_polygon(data = body, aes(x, y), fill = "#d3e6ee", colour = teal, linewidth = .8),
         geom_polygon(data = ellipse(x, tank_h), aes(x, y), fill = "#eef6f9", colour = teal, linewidth = .8),
         annotate("point", x = x - .62, y = -.46, shape = symbol, size = 5, stroke = 1.3, colour = ink, fill = ink),
         annotate("text", x = x + c(-.02, .27, .56), y = -.46, label = c("73%", ":", "27%"), size = 5.6,
                  fontface = "bold", colour = c(cols[1], ink, cols[2]))),
    Map(draw_sil, x + pos$x, pos$y, sample(rep(cols, c(n_common, n - n_common))), runif(n, -28, 28), .4))
}
tank_x <- c(1, 3.02, 5.38, 7.4)
heading <- function(i, label) list(
  annotate("text", x = mean(tank_x[i]), y = 2.84, label = label, fontface = "bold", colour = dark, size = 5.8),
  annotate("segment", x = tank_x[i[1]] - tank_w / 2, xend = tank_x[i[2]] + tank_w / 2, y = 2.58, yend = 2.58, colour = dark, linewidth = .7))
key <- function(x, col, label, a = nymph, rot = 90, face = "italic") list(
  draw_sil(x, -.98, col, rot, .55, a),
  annotate("text", x = x + .36, y = -.98, label = label, fontface = face, colour = col, size = 5.2, hjust = 0))
design_fig <- function(file, high, low, predator) {
  set.seed(seed)   # same shuffle in both languages, whatever ran before
  save_fig(file,
    ggplot() +
      tank(tank_x[1], n_high, "vesperum", 0) + tank(tank_x[2], n_high, "ebrium", 2) +
      tank(tank_x[3], n_low, "vesperum", 15) + tank(tank_x[4], n_low, "ebrium", 17) +
      heading(1:2, high) + heading(3:4, low) +
      key(.4, col_vesp, "Enallagma vesperum") + key(3.2, col_ebr, "Enallagma ebrium") +
      key(5.7, ink, predator, fish, 0, "plain") +
      coord_equal(xlim = c(.03, 8.37), ylim = c(-1.22, 3.02), expand = FALSE) + theme_void(), 8.34, 4.24)
}
design_fig("siepielski-design", "High total: 165 per cage", "Low total: 55 per cage", "fish in every cage")
design_fig("siepielski-design-pt", "Total alto: 165 por gaiola", "Total baixo: 55 por gaiola", "peixes em toda gaiola")   # used by ../nicho-teoria-neutra

cat(format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z", tz = "America/Campo_Grande"),
    "✅ BCI: J =", j_bci, "S =", length(bci_n), "| neutral mean S =", round(mean(colSums(sims)), 1), "\n")
