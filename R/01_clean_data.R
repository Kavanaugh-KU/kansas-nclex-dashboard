# =============================================================================
# 01_clean_data.R
# Kansas NCLEX first-time pass rates, 2021-2025: wide tables -> tidy data
#
# Source: Kansas State Board of Nursing (KSBN), "Program Summary - All First
#   Time [RN|PN] Candidates Educated in Kansas through December 31, 2025".
#   Pass rates obtained by KSBN from NCS Pearson & NCSBN, 1/12/2026.
#   Original PDFs are kept in data/raw/.
#
# Data acquisition: KSBN publishes these tables only as PDFs. Each table was
#   transcribed to CSV (data/raw/ksbn_rn_wide.csv, ksbn_pn_wide.csv,
#   benchmarks.csv) and checked against the PDF's own 3-year average column.
#
# Output: data/nclex_programs.csv  (one row per program x exam x year)
#         data/nclex_benchmarks.csv (Kansas and national rates by year)
# Run from the project root:  source("R/01_clean_data.R")
# =============================================================================

library(dplyr)
library(tidyr)
library(readr)

read_wide <- function(path, exam) {
  read_csv(path, col_types = cols(.default = col_character())) %>%
    mutate(exam = exam)
}

wide <- bind_rows(
  read_wide("data/raw/ksbn_rn_wide.csv", "RN"),
  read_wide("data/raw/ksbn_pn_wide.csv", "PN")
)

# --- Pivot the year columns from wide to long (tidyr::pivot_longer) ----------
programs <- wide %>%
  select(program, type, exam, starts_with("y20")) %>%
  pivot_longer(starts_with("y20"), names_to = "year", values_to = "raw") %>%
  mutate(
    year      = as.integer(sub("y", "", year)),
    raw       = trimws(raw),
    pass_rate = suppressWarnings(as.numeric(raw)),
    # Non-numeric cells in the PDF carry meaning; keep it as a status column
    status = case_when(
      !is.na(pass_rate)                 ~ "reported",
      tolower(raw) == "new"             ~ "new program (no rate yet)",
      raw %in% c("no data", "no PN grads") ~ "no graduates tested",
      TRUE                              ~ "not operating"
    ),
    # Program label that is unique across exams (Rasmussen has ADN and BSN)
    label = paste0(program, " (", type, ")"),
    # Next Generation NCLEX launched April 1, 2023
    era = if_else(year >= 2023, "NGN (2023-2025)", "Pre-NGN (2021-2022)")
  ) %>%
  select(exam, type, program, label, year, era, pass_rate, status)

# --- Program-level summary columns kept from the PDF ------------------------
program_info <- wide %>%
  transmute(label = paste0(program, " (", type, ")"),
            alltime_2025 = suppressWarnings(as.numeric(alltime_2025)),
            avg_3yr      = suppressWarnings(as.numeric(avg_3yr)))

programs <- programs %>% left_join(program_info, by = "label")

benchmarks <- read_csv("data/raw/benchmarks.csv", show_col_types = FALSE)

write_csv(programs,   "data/nclex_programs.csv")
write_csv(benchmarks, "data/nclex_benchmarks.csv")

message("Wrote ", nrow(programs), " program-year rows for ",
        n_distinct(programs$label), " programs.")
