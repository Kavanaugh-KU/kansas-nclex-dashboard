# R/plots.R -- chart builders shared by the Shiny app (server.R) and the
# figure-export script (R/02_export_figures.R). Requires objects from global.R.

plot_trend <- function(exam_sel = "RN", show_ngn = TRUE) {
  d <- benchmarks %>% filter(exam == exam_sel)
  ends <- d %>% filter(year == max(year))
  p <- ggplot(d, aes(year, pass_rate, color = group))
  if (isTRUE(show_ngn)) {
    p <- p +
      annotate("rect", xmin = 2022.75, xmax = 2025.3, ymin = 70, ymax = 100,
               fill = "#f2f2f2", alpha = 0.8) +
      annotate("text", x = 2022.8, y = 99, hjust = 0, size = 4, color = ink_2,
               label = "Next Generation NCLEX (from April 2023)")
  }
  p +
    geom_line(linewidth = 1.2) +
    geom_point(size = 3.5, stroke = 1.5, fill = "white", shape = 21) +
    geom_text(data = ends, aes(label = paste0(group, " ", sprintf("%.1f%%", pass_rate))),
              hjust = -0.12, size = 4.6, color = ink, show.legend = FALSE) +
    scale_color_manual(values = bench_colors, guide = "none") +
    scale_x_continuous(breaks = 2021:2025, expand = expansion(add = c(0.2, 1.1))) +
    scale_y_continuous(limits = c(70, 100), breaks = seq(70, 100, 5),
                       labels = function(x) paste0(x, "%")) +
    labs(title = paste0("NCLEX-", exam_sel, " first-time pass rate: Kansas vs. national"),
         subtitle = "Kansas beat the national rate every year. Y-axis starts at 70% to show change.",
         x = NULL, y = NULL, caption = source_caption) +
    theme_nclex()
}

plot_spread <- function(types = c("ADN", "BSN", "PN"), threshold = 80, points = TRUE) {
  d <- reported %>% filter(type %in% types)
  p <- ggplot(d, aes(factor(year), pass_rate, color = type)) +
    geom_hline(yintercept = threshold, color = critical, linetype = "dashed", linewidth = 0.6) +
    geom_boxplot(outlier.shape = NA, fill = NA, linewidth = 0.7, width = 0.65) +
    facet_wrap(~ type, labeller = as_labeller(type_names)) +
    scale_color_manual(values = type_colors, guide = "none") +
    scale_y_continuous(limits = c(40, 100), breaks = seq(40, 100, 10),
                       labels = function(x) paste0(x, "%")) +
    labs(title = "How widely do programs vary each year?",
         subtitle = paste0("Each box = one year's programs. Dashed red line = ", threshold, "% threshold."),
         x = NULL, y = "First-time pass rate", caption = source_caption) +
    theme_nclex()
  if (isTRUE(points)) {
    set.seed(824)
    p <- p + geom_jitter(width = 0.15, height = 0, size = 2, alpha = 0.55)
  }
  p
}

plot_heat <- function(type_sel = "ADN", threshold = 80, sort_by = "ngn", base_size = 13) {
  d <- programs %>% filter(type == type_sel)
  ord <- d %>% group_by(label) %>%
    summarise(ngn = mean(pass_rate[year >= NGN_YEAR], na.rm = TRUE), .groups = "drop") %>%
    mutate(ngn = ifelse(is.nan(ngn), -Inf, ngn))
  lev <- if (sort_by == "ngn") ord$label[order(ord$ngn)] else sort(unique(d$label), decreasing = TRUE)
  d <- d %>% mutate(label = factor(label, levels = lev),
                    yr = factor(year),
                    below = !is.na(pass_rate) & pass_rate < threshold,
                    txt = case_when(!is.na(pass_rate) ~ sprintf("%.0f%s", pass_rate, ifelse(below, "!", "")),
                                    status == "new program (no rate yet)" ~ "new",
                                    status == "no graduates tested" ~ "n/a",
                                    TRUE ~ ""))
  # Text color is chosen per cell (white on dark tiles, dark on light tiles)
  # using two plain layers instead of a color scale.
  dark  <- d %>% filter(!is.na(pass_rate) & pass_rate >= 88)
  light <- d %>% filter(!(!is.na(pass_rate) & pass_rate >= 88))
  flag  <- d %>% filter(below)
  ggplot(d, aes(x = yr, y = label)) +
    geom_tile(aes(fill = pass_rate), color = "white", linewidth = 1.5) +
    geom_tile(data = flag, fill = NA, color = critical, linewidth = 1.1,
              width = 0.92, height = 0.86) +
    geom_text(data = dark,  aes(label = txt), color = "white", size = 3.8) +
    geom_text(data = light, aes(label = txt), color = ink, size = 3.8) +
    scale_fill_gradient(low = "#cce3fd", high = "#0e3d7e", limits = c(40, 100),
                        breaks = c(40, 60, 80, 100),
                        na.value = "#f0f0f0", name = "Pass rate (%)") +
    labs(title = paste0(type_names[type_sel], " programs, 2021-2025"),
         subtitle = paste0("Red outline and '!' = below ", threshold, "%. Strongest 2023-25 programs at top."),
         x = NULL, y = NULL, caption = source_caption) +
    theme_nclex(base_size) +
    theme(panel.grid.major = element_blank(), panel.grid.minor = element_blank(),
          legend.position = "bottom")
}

plot_compare <- function(labels) {
  d <- programs %>% filter(label %in% labels) %>% mutate(label = factor(label, levels = labels))
  ref <- benchmarks %>% filter(group == "Kansas", exam %in% unique(d$exam)) %>%
    mutate(ref = paste0("Kansas ", exam, " rate"))
  cols <- setNames(unname(type_colors)[seq_along(labels)], labels)
  ggplot(d, aes(year, pass_rate)) +
    geom_line(data = ref, aes(group = ref), color = "#8c8c8c", linewidth = 1, linetype = "dashed") +
    geom_text(data = filter(ref, year == 2025), aes(label = ref), hjust = -0.1,
              color = ink_2, size = 3.8) +
    geom_line(aes(color = label), linewidth = 1.2, na.rm = TRUE) +
    geom_point(aes(color = label), size = 3.5, shape = 21, fill = "white", stroke = 1.5, na.rm = TRUE) +
    scale_color_manual(values = cols, name = NULL) +
    scale_x_continuous(breaks = 2021:2025, expand = expansion(add = c(0.2, 0.9))) +
    scale_y_continuous(labels = function(x) paste0(x, "%")) +
    guides(color = guide_legend(ncol = 1)) +
    labs(title = "Selected programs vs. the Kansas rate", x = NULL, y = NULL,
         caption = source_caption) +
    theme_nclex()
}

plot_scorecard <- function(threshold = 80, types = c("ADN", "BSN", "PN")) {
  lv <- c("Met threshold every NGN year", "Missed threshold once",
          "Missed threshold 2+ years", "Limited history (< 3 NGN years)")
  s <- scorecard(threshold, types) %>% count(type, status) %>%
    mutate(status = factor(status, levels = rev(lv)))
  status_cols <- c("Met threshold every NGN year" = "#0aac23",
                   "Missed threshold once"        = "#fbb315",
                   "Missed threshold 2+ years"    = critical,
                   "Limited history (< 3 NGN years)" = "#bdbdbd")
  ggplot(s, aes(n, status, fill = status)) +
    geom_col(width = 0.65) +
    geom_text(aes(label = n), hjust = -0.3, size = 4.5, color = ink) +
    facet_wrap(~ type, labeller = as_labeller(type_names)) +
    scale_fill_manual(values = status_cols, guide = "none") +
    scale_x_continuous(expand = expansion(mult = c(0, 0.2))) +
    labs(title = paste0("Who met ", threshold, "% every year since NGN?"),
         subtitle = "Programs by number of 2023-25 years below the threshold",
         x = "Programs", y = NULL) +
    theme_nclex() + theme(panel.grid.major.y = element_blank(),
                          panel.grid.major.x = element_line(color = "#e6e6e6"))
}
