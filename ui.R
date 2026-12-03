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
        "registered nurse (RN) program, both associate degree (ADN) and",
        "bachelor's degree (BSN), and every practical nurse (PN) education program",
        "from 2021 to 2025."),
      h4("What you can do here"),
      tags$ul(
        tags$li(strong("Statewide trend:"), " compare Kansas with the national pass rate, before and after the Next Generation NCLEX (NGN) launched in April 2023."),
        tags$li(strong("Program spread:"), " see how widely programs vary each year, by degree type."),
        tags$li(strong("Heat map:"), " scan every program across all five years and identify those below a chosen threshold."),
        tags$li(strong("Compare programs:"), " choose specific schools and plot them against the Kansas rate."),
        tags$li(strong("Partner scorecard:"), " a sortable, downloadable table that flags programs by how consistently they met the threshold after NGN.")
      ),
      h4("Where the data come from"),
      p("Kansas State Board of Nursing (KSBN) multi-year program summaries for",
        "all first-time candidates educated in Kansas, through December 31, 2025",
        "(pass rates obtained from NCS Pearson and NCSBN, 1/12/2026). The PDFs",
        "were transcribed to CSV, verified against each program's published",
        "3-year average, and reshaped to tidy format (R/01_clean_data.R)."),
      h4("Potential limitations"),
      tags$ul(
        tags$li(strong("Small programs vary more."), " The state reports percentages, not how many graduates tested. In a class of 8, one result moves the rate significantly."),
        tags$li(strong("Pass rates are not the whole picture."), " They do nt reflect cost, clinical training, or retention."),
        tags$li(strong("Blank years are not zeros."), " A 'new' or 'n/a' cell means a program had no reportable rate that year, not that no one passed."),
        tags$li(strong("The exam changed in 2023."), " Rates before and after the Next Generation NCLEX are not directly comparable, so only programs within the same period should be compared.")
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
                       multiple = TRUE, options = list(maxItems = 3, plugins = list("remove_button"))),
        helpText("Type any part of a name to search. Click x to remove a program.",
                 "Three programs at most so each linke keeps a distinct,",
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
