# ui.R -- user interface
# Kansas NCLEX Pass-Rate Explorer (DATA 824 Final Project)

shinyUI(navbarPage(
  title = "Kansas NCLEX Pass-Rate Explorer",
  id = "tabs",

  # ---- 1. About ---------------------------------------------------------------
  tabPanel("About",
    fluidRow(column(8, offset = 1,
      h2("Which Kansas nursing programs produce licensure-ready graduates?"),
      p("This app explores first-time NCLEX pass rates for every Kansas",
        "registered nurse (RN) and practical nurse (PN) education program",
        "from 2021 to 2025. It was built for a hospital nursing-workforce",
        "committee deciding which schools to prioritize for clinical",
        "partnerships and new-graduate hiring."),
      h4("What you can do here"),
      tags$ul(
        tags$li(strong("Statewide trend:"), " compare Kansas with the national pass rate, before and after the Next Generation NCLEX (NGN) launched in April 2023."),
        tags$li(strong("Program spread:"), " see how widely programs vary each year, by degree type."),
        tags$li(strong("Heat map:"), " scan every program across all five years and spot those below a chosen threshold."),
        tags$li(strong("Compare programs:"), " pick specific schools and plot them against the Kansas rate."),
        tags$li(strong("Partner scorecard:"), " a sortable, downloadable table that flags programs by how consistently they met the threshold after NGN.")
      ),
      h4("Where the data come from"),
      p("Kansas State Board of Nursing (KSBN) multi-year program summaries for",
        "all first-time candidates educated in Kansas, through December 31, 2025",
        "(pass rates obtained from NCS Pearson and NCSBN, 1/12/2026). The PDFs",
        "were transcribed to CSV, verified against each program's published",
        "3-year average, and reshaped to tidy format (R/01_clean_data.R)."),
      h4("Read with care"),
      tags$ul(
        tags$li("KSBN publishes rates, not candidate counts. A program with 8 graduates moves 12.5 points per test taker, so small programs swing widely."),
        tags$li("Pass rates are one outcome. They say nothing about cost, clinical hours, retention, or graduate fit."),
        tags$li("'New', 'no data' and 'no graduates' cells are kept as statuses, never treated as zero.")
      ),
      br()
    ))
  ),

  # ---- 2. Statewide trend -----------------------------------------------------
  tabPanel("Statewide trend",
    fluidRow(
      column(3, wellPanel(
        radioButtons("trend_exam", "Exam", choices = c("NCLEX-RN" = "RN", "NCLEX-PN" = "PN")),
        checkboxInput("trend_ngn", "Mark the NGN launch (April 2023)", TRUE),
        helpText("Kansas is plotted in blue; the national rate is the gray reference.",
                 "The y-axis starts at 70% to show change; the axis break is labeled.")
      )),
      column(9,
        plotOutput("trend_plot", height = "430px", hover = hoverOpts("trend_hover")),
        uiOutput("trend_hover_text"),
        h4("Gap: Kansas minus national (percentage points)"),
        tableOutput("trend_table")
      )
    )
  ),

  # ---- 3. Program spread ------------------------------------------------------
  tabPanel("Program spread",
    fluidRow(
      column(3, wellPanel(
        checkboxGroupInput("spread_types", "Program type",
                           choices = c("ADN", "BSN", "PN"), selected = c("ADN", "BSN", "PN")),
        sliderInput("spread_threshold", "Threshold line (%)", min = 70, max = 95, value = 80, step = 1),
        checkboxInput("spread_points", "Show individual programs", TRUE),
        helpText("Boxes show the middle 50% of programs; the line in each box is the median.")
      )),
      column(9,
        plotOutput("spread_plot", height = "480px"),
        uiOutput("spread_summary")
      )
    )
  ),

  # ---- 4. Heat map ------------------------------------------------------------
  tabPanel("Heat map",
    fluidRow(
      column(3, wellPanel(
        radioButtons("heat_type", "Program type",
                     choices = c("ADN", "BSN", "PN"), selected = "ADN"),
        sliderInput("heat_threshold", "Flag rates below (%)", min = 70, max = 95, value = 80, step = 1),
        radioButtons("heat_sort", "Sort programs by",
                     choices = c("NGN-era average (2023-25)" = "ngn", "Name" = "name")),
        helpText("Darker blue = higher pass rate. A red outline and '!' mark",
                 "a rate below the threshold. Gray = no reported rate.")
      )),
      column(9, plotOutput("heat_plot", height = "720px"))
    )
  ),

  # ---- 5. Compare programs ----------------------------------------------------
  tabPanel("Compare programs",
    fluidRow(
      column(3, wellPanel(
        selectizeInput("cmp_programs", "Choose up to 3 programs",
                       choices = sort(unique(programs$label)),
                       selected = c("University of Kansas SON (BSN)",
                                    "Johnson County Comm. College (ADN)",
                                    "Kansas City KS Comm. College (ADN)"),
                       multiple = TRUE, options = list(maxItems = 3)),
        helpText("Three programs at most so each line keeps a distinct,",
                 "colorblind-safe color. The Kansas rate for the matching",
                 "exam is the gray reference line.")
      )),
      column(9,
        plotOutput("cmp_plot", height = "430px"),
        DTOutput("cmp_table")
      )
    )
  ),

  # ---- 6. Partner scorecard ---------------------------------------------------
  tabPanel("Partner scorecard",
    fluidRow(
      column(3, wellPanel(
        checkboxGroupInput("sc_types", "Program type",
                           choices = c("ADN", "BSN", "PN"), selected = c("ADN", "BSN", "PN")),
        sliderInput("sc_threshold", "Pass-rate threshold (%)", min = 70, max = 95, value = 80, step = 1),
        downloadButton("sc_download", "Download table (CSV)")
      )),
      column(9,
        plotOutput("sc_plot", height = "380px"),
        DTOutput("sc_table")
      )
    )
  )
))
