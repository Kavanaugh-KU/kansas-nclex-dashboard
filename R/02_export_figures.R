# R/02_export_figures.R -- save the app's key charts as PNGs for the slide deck
# Run from the project root:  source("R/02_export_figures.R")
source("global.R")
dir.create("figures", showWarnings = FALSE)
save_fig <- function(p, name, w = 11, h = 5.6) ggsave(file.path("figures", name), p, width = w, height = h, dpi = 200, bg = "white")
save_fig(plot_trend("RN"), "01_trend_rn.png")
save_fig(plot_trend("PN"), "02_trend_pn.png")
save_fig(plot_spread(), "03_spread.png")
save_fig(plot_heat("ADN", base_size = 12), "04_heat_adn.png", w = 9, h = 7.6)
save_fig(plot_scorecard(), "05_scorecard.png")
save_fig(plot_compare(c("University of Kansas SON (BSN)", "Johnson County Comm. College (ADN)",
                        "Kansas City KS Comm. College (ADN)")), "06_compare_kc.png")
message("Figures saved to figures/")
