# global.R -- loaded once before ui.R and server.R
# Kansas NCLEX Pass-Rate Explorer (DATA 824 Final Project)

library(shiny)
library(ggplot2)
library(dplyr)
library(tidyr)
library(readr)
library(scales)
library(DT)

# Re-build the tidy files from the raw transcriptions if they are missing
if (!file.exists("data/nclex_programs.csv")) source("R/01_clean_data.R")

programs   <- read_csv("data/nclex_programs.csv",   show_col_types = FALSE)
benchmarks <- read_csv("data/nclex_benchmarks.csv", show_col_types = FALSE)

reported <- programs %>% filter(!is.na(pass_rate))

# ---- Visual system -----------------------------------------------------------
# Categorical slots 1-3 (validated colorblind-safe as a set); used in fixed order
type_colors  <- c(ADN = "#257de0", BSN = "#f47230", PN = "#00b894")
type_names   <- c(ADN = "ADN (associate RN)", BSN = "BSN (bachelor's RN)",
                  PN  = "PN (practical nurse)")
bench_colors <- c(Kansas = "#257de0", National = "#8c8c8c")  # national = context gray
critical     <- "#dc3c3d"                                    # reserved status color
ink          <- "#191919"
ink_2        <- "#666666"

NGN_YEAR <- 2023   # Next Generation NCLEX launched April 1, 2023

theme_nclex <- function(base_size = 14) {
  theme_minimal(base_size = base_size) +
    theme(
      text               = element_text(color = ink),
      plot.title         = element_text(face = "bold", size = base_size + 2),
      plot.subtitle      = element_text(color = ink_2),
      plot.caption       = element_text(color = ink_2, size = base_size - 4, hjust = 0),
      plot.caption.position = "plot", plot.title.position = "plot",
      axis.text          = element_text(color = ink_2),
      panel.grid.minor   = element_blank(),
      panel.grid.major.x = element_blank(),
      panel.grid.major.y = element_line(color = "#e6e6e6", linewidth = 0.4),
      legend.position    = "top",
      legend.justification = "left",
      strip.text         = element_text(face = "bold", hjust = 0)
    )
}

source_caption <- "Source: Kansas State Board of Nursing (NCS Pearson/NCSBN data, 1/12/2026). First-time candidates educated in Kansas."

# ---- Program scorecard (used by the Partner Scorecard tab) -------------------
scorecard <- function(threshold = 80, types = c("ADN", "BSN", "PN")) {
  reported %>%
    filter(type %in% types) %>%
    group_by(label, program, type, exam) %>%
    summarise(
      pre_ngn   = mean(pass_rate[year <  NGN_YEAR]),
      ngn       = mean(pass_rate[year >= NGN_YEAR]),
      rate_2025 = pass_rate[year == 2025][1],
      ngn_years = sum(year >= NGN_YEAR),
      years_below = sum(year >= NGN_YEAR & pass_rate < threshold),
      lowest_ngn  = min(pass_rate[year >= NGN_YEAR]),
      .groups = "drop"
    ) %>%
    mutate(
      pre_ngn = ifelse(is.nan(pre_ngn), NA, pre_ngn),
      change  = ngn - pre_ngn,
      status  = case_when(
        ngn_years < 3   ~ "Limited history (< 3 NGN years)",
        years_below == 0 ~ "Met threshold every NGN year",
        years_below == 1 ~ "Missed threshold once",
        TRUE             ~ "Missed threshold 2+ years"
      )
    ) %>%
    arrange(desc(ngn))
}

source("R/plots.R")
