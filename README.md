# Kansas NCLEX Pass-Rate Explorer

**DATA 824 – Data Visualization and Acquisition · Final Project (Product Development)**
Author: Jaime Kavanaugh · University of Kansas · December 2026

An interactive R Shiny app that explores first-time NCLEX pass rates for every
Kansas registered nurse (RN) and practical nurse (PN) education program from
2021 to 2025. The app is framed for a hospital nursing-workforce committee
deciding which schools to prioritize for clinical partnerships and
new-graduate hiring.

---

## What the app does

| Tab | Question it answers | Course skills used |
|---|---|---|
| **About** | What are the data and how should they be read? | Background, data documentation |
| **Statewide trend** | How does Kansas compare with the nation, before and after the Next Generation NCLEX (NGN, April 2023)? | Time series (line chart for ordered years), annotation, hover tooltip |
| **Program spread** | How much do programs vary each year, by degree type? | Box plots + jittered points, facets, reference line |
| **Heat map** | Which programs fell below a chosen threshold, and when? | Heat map, sequential color scale, threshold flags |
| **Compare programs** | How do specific schools track against the Kansas rate? | Multi-series line chart, reference line, data table |
| **Partner scorecard** | Which programs met the threshold every year since NGN? | Summary bar chart, sortable/filterable table, CSV download |

Every slider and checkbox updates the charts immediately (Shiny reactivity).

## How to run it

**Option 1: run directly from GitHub (no download needed).** In R or RStudio:

```r
install.packages(c("shiny", "ggplot2", "dplyr", "tidyr", "readr", "scales", "DT"))
shiny::runGitHub("kansas-nclex-dashboard", "Kavanaugh-KU")
```

**Option 2: download and run locally.**

1. On this page, click the green **Code** button → **Download ZIP**, then unzip it.
2. Double-click **`kansas-nclex-dashboard.Rproj`** to open the project in RStudio
   (this sets the working directory to the project folder).
3. Install the packages above if needed, then run:

```r
shiny::runApp()
```

The tidy data files are included, so the app runs immediately. To rebuild them
from the raw KSBN transcriptions, run `source("R/01_clean_data.R")` first.

## Where the data come from

- **Source:** Kansas State Board of Nursing (KSBN), *Program Summary – All First
  Time Registered Nurse / Practical Nurse Candidates Educated in Kansas through
  December 31, 2025*. KSBN obtained the pass rates from NCS Pearson and the
  National Council of State Boards of Nursing (NCSBN) on 1/12/2026.
  Original PDFs: `data/raw/`.
- **Coverage:** 39 RN programs (23 ADN, 16 BSN) and 23 PN programs, 2021–2025,
  plus Kansas and national first-time pass rates for each exam and year.
  310 program-year records in total.
- **Acquisition:** KSBN publishes these tables only as PDFs. Each table was
  transcribed to CSV (`data/raw/*_wide.csv`, `data/raw/benchmarks.csv`) and
  verified against the 3-year average that KSBN prints for each program.
- **Wrangling:** `R/01_clean_data.R` reshapes the wide tables to tidy long
  format with `tidyr::pivot_longer()`. It keeps non-numeric cells ("new",
  "no data", "no PN grads") as a `status` column rather than treating them as
  zero, and adds an `era` variable (pre-NGN 2021–22 vs. NGN 2023–25).

## Repository structure

```
kansas-nclex-dashboard/
├── global.R                 # packages, data loading, colors, theme, scorecard logic
├── ui.R                     # user interface (tabs, inputs)
├── server.R                 # reactive outputs
├── R/
│   ├── _disable_autoload.R  # stops Shiny auto-running these scripts at launch
│   ├── 01_clean_data.R      # raw CSV -> tidy data (reproducible pipeline)
│   ├── 02_export_figures.R  # saves chart PNGs used in the slide deck
│   └── plots.R              # chart functions shared by the app and the export script
├── data/
│   ├── nclex_programs.csv   # tidy: one row per program x year
│   ├── nclex_benchmarks.csv # Kansas and national rates by exam and year
│   └── raw/                 # KSBN source PDFs and transcribed wide CSVs
├── figures/                 # exported charts
├── kansas-nclex-dashboard.Rproj  # open this in RStudio
└── README.md
```

## Design choices (visualization principles)

- **Expressiveness:** years are ordered, so trends use line charts. Program
  type is nominal, so it uses facets and distinct hues, never an implied order.
- **Effectiveness (Munzner):** pass rate, the key quantity, is encoded by
  position on a common scale. Color is a secondary channel.
- **Graphical integrity (Tufte):** the trend chart's y-axis starts at 70%. This
  is a deliberate choice, labeled in the subtitle: lines encode change rather
  than totals, so there is no bar length for the axis to distort (lie factor
  stays ~1). Box plots and the heat map use a 40–100% range that includes every
  observed value.
- **Minimal chart junk:** light gridlines, no 3-D effects, direct labels on
  line ends in place of a separate legend.
- **Accessible color:** the three program-type hues were checked for
  colorblind separation. The heat map uses a single-hue sequential scale.
  Below-threshold cells are flagged with an outline **and** a "!" symbol,
  so the flag never depends on color alone.

## Limitations

- KSBN reports rates, not candidate counts. Small programs swing widely (one
  test taker in a class of 8 moves the rate by 12.5 points), and the 3-year
  averages may be weighted by candidates (Donnelly College ADN's published
  average differs from the simple mean of its three yearly rates).
- First-time pass rate is a single outcome. It does not capture cost, clinical
  hours, retention, or graduate fit.
- 2021–2022 rates reflect pandemic-era disruption as well as the pre-NGN exam,
  so the before/after comparison is descriptive, not causal.

## Course modules applied

Data acquisition (public regulatory PDFs → CSV) · Data wrangling (dplyr/tidyr,
pivoting) · Exploratory analysis (distributions, box plots) · Two and many
variables (facets, color by group) · Many-plot types (heat map, time series) ·
Visualization & design principles (Tufte, Munzner) · Shiny · Git/GitHub.
