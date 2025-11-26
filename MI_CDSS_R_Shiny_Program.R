# MI Diagnostic Support Shiny App
# R Shiny implementation with royal blue and white theme

library(shiny)
library(shinydashboard)
library(shinyjs)
library(ggplot2)
library(DT)

# Independent variables
NICE_Guideline <- "https://www.nice.org.uk/guidance/cg95/chapter/Recommendations#people-presenting-with-acute-chest-pain"
STEMI_ICD10_Code <- "121.3"
NSTEMI_ICD10_Code <- "121.4"
ASPIRIN_SNOMEDCT_Code <- "387458008"
TICAGRELOR_SNOMEDCT_Code <- "1010542009"
PCI_OPCS4_Code <- "K75"
ANGIO_OPCS4_Code <- "K63.4"

# Risk factor weights
risk_weight <- list(
  "Patient 40 years or above" = 1, 
  "Pain radiating to the left jaw/neck/arm" = 1.5,
  "Previous history of chest pain" = 1.5, 
  "Family history of MI" = 1,
  "Patient is a smoker" = 1.5, 
  "Hyperlipidemia history" = 1, 
  "Hyperglycemic history" = 1, 
  "Hypertension history" = 1,
  "Troponin > 0.04" = 2, 
  "ST-segment elevation" = 2
)

# User credentials
access_details <- data.frame(
  username = c("Emmanuel Okeudo"),
  password = c("2413267"),
  stringsAsFactors = FALSE
)

# UI definition
ui <- fluidPage(
  useShinyjs(),
  tags$head(
    tags$style(HTML("
      /* Royal blue theme */
      .skin-blue .main-header .logo { background-color: #1e3c72; }
      .skin-blue .main-header .navbar { background-color: #2a4fa8; }
      .skin-blue .main-header .logo:hover { background-color: #1e3c72; }
      .skin-blue .main-header .navbar .sidebar-toggle:hover { background-color: #1e3c72; }
      .skin-blue .main-sidebar { background-color: #2a4fa8; }
      .skin-blue .main-sidebar .sidebar .sidebar-menu a { color: #ffffff; }
      .skin-blue .main-sidebar .sidebar .sidebar-menu .active a { background-color: #1e3c72; }
      .box.box-primary { border-top-color: #2a4fa8; }
      .btn-primary { background-color: #2a4fa8; border-color: #1e3c72; }
      .btn-primary:hover { background-color: #1e3c72; border-color: #0c2461; }
      .content-wrapper { background-color: #f6f8ff; }
      
      /* Login screen */
      #loginPage { 
        display: flex;
        justify-content: center;
        align-items: center;
        height: 100vh;
        background-color: #f6f8ff;
      }
      #loginBox { 
        width: 400px; 
        background-color: white; 
        padding: 30px; 
        border-radius: 5px; 
        box-shadow: 0 0 15px rgba(0,0,0,0.1);
      }
      .app-title {
        color: #2a4fa8;
        text-align: center;
        margin-bottom: 20px;
        font-size: 24px;
        font-weight: bold;
      }
      .login-input { 
        margin-bottom: 15px; 
      }
      #loginError { 
        color: #dc3545; 
        margin-top: 10px;
        text-align: center; 
      }
      
      /* Risk factors */
      .risk-factor-box { 
        border-left: 4px solid #2a4fa8; 
        padding: 15px; 
        margin-bottom: 10px; 
        background-color: white;
        border-radius: 4px;
      }
      
      /* Diagnosis output */
      .diagnosis-result {
        padding: 15px;
        border-radius: 4px;
        background-color: #f6f8ff;
        margin-top: 15px;
      }
    "))
  ),
  
  # Login Page
  div(id = "loginPage",
      div(id = "loginBox",
          div(class = "app-title", "MI Diagnostic Support"),
          div(class = "login-input", textInput("username", "Username:", width = "100%")),
          div(class = "login-input", passwordInput("password", "Password:", width = "100%")),
          div(align = "center", 
              actionButton("loginBtn", "Login", class = "btn-primary", style = "width: 100%;")),
          div(id = "loginError")
      )
  ),
  
  # Main App - Initially Hidden
  hidden(
    div(id = "mainApp",
        dashboardPage(
          skin = "blue",
          dashboardHeader(title = "MI Diagnostic Support"),
          dashboardSidebar(
            sidebarMenu(id = "sidebar",
                        menuItem("Diagnosis", tabName = "diagnosis", icon = icon("stethoscope")),
                        menuItem("History", tabName = "history", icon = icon("history")),
                        menuItem("Guidelines", tabName = "guidelines", icon = icon("file-medical")),
                        menuItem("Statistics", tabName = "statistics", icon = icon("chart-bar")),
                        actionButton("logoutBtn", "Logout", icon = icon("sign-out-alt"), 
                                     style = "color: white; background-color: transparent; border: none; width: 100%; text-align: left; padding: 10px 15px;")
            )
          ),
          dashboardBody(
            tabItems(
              # Diagnosis Tab
              tabItem(tabName = "diagnosis",
                      fluidRow(
                        box(
                          title = "MI Risk Assessment", width = 12, status = "primary",
                          p("Select all risk factors that apply to the patient:"),
                          div(
                            lapply(names(risk_weight), function(factor) {
                              div(class = "risk-factor-box",
                                  checkboxInput(gsub("[^a-zA-Z0-9]", "_", factor), factor, FALSE)
                              )
                            })
                          ),
                          div(style = "text-align: center; margin-top: 20px;",
                              actionButton("assessBtn", "Assess Risk", class = "btn-primary")
                          )
                        )
                      ),
                      
                      # Results will be inserted here dynamically
                      uiOutput("diagnosisResultUI")
              ),
              
              # History Tab
              tabItem(tabName = "history",
                      fluidRow(
                        box(
                          title = "Diagnosis History", width = 12, status = "primary",
                          DTOutput("historyTable")
                        )
                      )
              ),
              
              # Guidelines Tab
              tabItem(tabName = "guidelines",
                      fluidRow(
                        box(
                          title = "NICE Guidelines", width = 12, status = "primary",
                          p("Follow the link to view NICE guideline for MI diagnosis:"),
                          a(href = NICE_Guideline, NICE_Guideline, target = "_blank"),
                          hr(),
                          h4("Reference Codes:"),
                          tags$ul(
                            tags$li(paste("STEMI ICD-10 Code:", STEMI_ICD10_Code)),
                            tags$li(paste("NSTEMI ICD-10 Code:", NSTEMI_ICD10_Code)),
                            tags$li(paste("Aspirin SNOMED CT Code:", ASPIRIN_SNOMEDCT_Code)),
                            tags$li(paste("Ticagrelor SNOMED CT Code:", TICAGRELOR_SNOMEDCT_Code)),
                            tags$li(paste("PCI OPCS-4 Code:", PCI_OPCS4_Code)),
                            tags$li(paste("Angiography OPCS-4 Code:", ANGIO_OPCS4_Code))
                          )
                        )
                      )
              ),
              
              # Statistics Tab
              tabItem(tabName = "statistics",
                      fluidRow(
                        box(
                          title = "Risk Level Distribution", width = 12, status = "primary",
                          plotOutput("riskDistribution", height = "400px")
                        )
                      )
              )
            )
          )
        )
    )
  )
)

# Server definition
server <- function(input, output, session) {
  # Store diagnosis history as reactive value
  diagnosis_history <- reactiveVal(data.frame(
    timestamp = character(),
    risk_score = numeric(),
    troponin = logical(),
    st_elevation = logical(),
    risk_level = character(),
    recommendation = character(),
    stringsAsFactors = FALSE
  ))
  
  # Login functionality - fixed to properly handle authentication
  observeEvent(input$loginBtn, {
    user_index <- which(access_details$username == input$username)
    
    if(length(user_index) > 0 && access_details$password[user_index] == input$password) {
      hide("loginPage")
      show("mainApp")
    } else {
      html("loginError", "Access denied. Invalid username or password.")
    }
  })
  
  # Fixed logout functionality with dedicated button
  observeEvent(input$logoutBtn, {
    # Clear form fields
    updateTextInput(session, "username", value = "")
    updateTextInput(session, "password", value = "")
    
    # Reset checkboxes in diagnosis tab
    for(factor in names(risk_weight)) {
      factor_id <- gsub("[^a-zA-Z0-9]", "_", factor)
      updateCheckboxInput(session, factor_id, value = FALSE)
    }
    
    # Clear diagnosis result if any
    output$diagnosisResultUI <- renderUI({ NULL })
    
    # Show login page and hide main app
    show("loginPage")
    hide("mainApp")
    
    # Reset any error messages
    html("loginError", "")
  })
  
  # Risk assessment - Fixed to use direct IDs and handle display results properly
  observeEvent(input$assessBtn, {
    # Calculate risk score
    risk_score <- 0
    risk_factors <- list()
    
    for(factor in names(risk_weight)) {
      factor_id <- gsub("[^a-zA-Z0-9]", "_", factor)
      if(!is.null(input[[factor_id]]) && input[[factor_id]]) {
        risk_score <- risk_score + risk_weight[[factor]]
        risk_factors[[factor]] <- risk_weight[[factor]]
      } else {
        risk_factors[[factor]] <- 0
      }
    }
    
    # Get specific risk factors for diagnosis - fixed IDs
    troponin <- !is.null(input$Troponin___0_04) && input$Troponin___0_04
    st_elevation <- !is.null(input$ST_segment_elevation) && input$ST_segment_elevation
    
    # Determine risk level and recommendations
    if(risk_score <= 3.5) {
      risk_level <- "Low risk"
      recommendation <- paste0("Low risk of MI. Administer 300mg of aspirin (SNOMED CT Code: ", 
                               ASPIRIN_SNOMEDCT_Code, 
                               "). Use clinical judgment to consider other pathology.")
      color <- "green"
    } else if(risk_score <= 6.5) {
      risk_level <- "Moderate risk"
      recommendation <- paste0("Moderate risk of MI. Administer 300mg of aspirin (SNOMED CT Code: ", 
                               ASPIRIN_SNOMEDCT_Code, 
                               "). Monitor patient and use clinical judgement to consider other pathology.")
      color <- "orange"
    } else {
      risk_level <- "High risk"
      color <- "red"
      
      if(st_elevation && troponin) {
        recommendation <- paste0("High risk of acute STEMI (ICD-10 Code: ", STEMI_ICD10_Code, 
                                 "). Administer 300mg of aspirin (SNOMED CT Code: ", ASPIRIN_SNOMEDCT_Code, 
                                 ") and ticagrelor (SNOMED CT Code: ", TICAGRELOR_SNOMEDCT_Code, 
                                 "). If symptoms persist, consider coronary angiography (OPCS-4 Code: ", 
                                 ANGIO_OPCS4_Code, ") and urgent PCI (OPCS-4 Code: ", PCI_OPCS4_Code, ").")
      } else if(troponin) {
        recommendation <- paste0("High risk of acute NSTEMI (ICD-10 Code: ", NSTEMI_ICD10_Code, 
                                 "). Administer 300mg of aspirin (SNOMED CT Code: ", ASPIRIN_SNOMEDCT_Code, 
                                 ") and ticagrelor (SNOMED CT Code: ", TICAGRELOR_SNOMEDCT_Code, 
                                 "). If symptoms persist, consider coronary angiography (OPCS-4 Code: ", 
                                 ANGIO_OPCS4_Code, ") and urgent PCI (OPCS-4 Code: ", PCI_OPCS4_Code, ").")
      } else {
        recommendation <- paste0("High risk of acute STEMI (ICD-10 Code: ", STEMI_ICD10_Code, 
                                 "). Administer 300mg of aspirin (SNOMED CT Code: ", ASPIRIN_SNOMEDCT_Code, 
                                 ") and ticagrelor (SNOMED CT Code: ", TICAGRELOR_SNOMEDCT_Code, 
                                 "). If symptoms persist, consider coronary angiography (OPCS-4 Code: ", 
                                 ANGIO_OPCS4_Code, ") and urgent PCI (OPCS-4 Code: ", PCI_OPCS4_Code, ").")
      }
    }
    
    # Update diagnosis history
    new_entry <- data.frame(
      timestamp = format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
      risk_score = risk_score,
      troponin = troponin,
      st_elevation = st_elevation,
      risk_level = risk_level,
      recommendation = recommendation,
      stringsAsFactors = FALSE
    )
    
    # Safely update history
    current_history <- diagnosis_history()
    diagnosis_history(rbind(current_history, new_entry))
    
    # Force UI update for diagnosis result
    output$diagnosisResultUI <- renderUI({
      # Create risk factors HTML
      selected_factors <- names(risk_factors)[risk_factors > 0]
      risk_factors_html <- ""
      if(length(selected_factors) > 0) {
        risk_factors_html <- "<strong>Selected Risk Factors:</strong><ul>"
        for(factor in selected_factors) {
          risk_factors_html <- paste0(risk_factors_html, "<li>", factor, " (Weight: ", risk_factors[[factor]], ")</li>")
        }
        risk_factors_html <- paste0(risk_factors_html, "</ul>")
      } else {
        risk_factors_html <- "<strong>No risk factors selected</strong>"
      }
      
      # Return UI elements
      fluidRow(
        box(
          title = "Diagnosis Results", width = 12, status = "primary",
          div(
            h4(paste("Risk Score:", risk_score)),
            HTML(risk_factors_html),
            div(
              style = paste0("margin-top: 20px; padding: 15px; border-radius: 5px; background-color: ", 
                             ifelse(color == "green", "#d4edda", 
                                    ifelse(color == "orange", "#fff3cd", "#f8d7da")), 
                             "; color: ", 
                             ifelse(color == "green", "#155724", 
                                    ifelse(color == "orange", "#856404", "#721c24")), ";"),
              h3(style = "margin-top: 0;", risk_level),
              p(recommendation)
            )
          )
        )
      )
    })
  })
  
  # History table
  output$historyTable <- renderDT({
    history_data <- diagnosis_history()
    if(nrow(history_data) == 0) {
      return(data.frame(Message = "No diagnosis history available yet."))
    }
    
    # Format for display
    display_data <- data.frame(
      Timestamp = history_data$timestamp,
      `Risk Score` = history_data$risk_score,
      `Risk Level` = history_data$risk_level,
      `Troponin Elevated` = ifelse(history_data$troponin, "Yes", "No"),
      `ST Elevation` = ifelse(history_data$st_elevation, "Yes", "No"),
      Recommendation = history_data$recommendation
    )
    
    datatable(
      display_data,
      options = list(
        pageLength = 10,
        dom = 'tip',
        scrollX = TRUE
      ),
      rownames = FALSE
    )
  })
  
  # Risk distribution plot
  output$riskDistribution <- renderPlot({
    history_data <- diagnosis_history()
    
    if(nrow(history_data) == 0) {
      return(
        ggplot() + 
          annotate("text", x = 0.5, y = 0.5, label = "No diagnosis history available yet") +
          theme_void()
      )
    }
    
    # Count risk levels
    risk_counts <- table(history_data$risk_level)
    plot_data <- data.frame(
      Risk_Level = names(risk_counts),
      Count = as.numeric(risk_counts)
    )
    
    # Define colors for risk levels
    risk_colors <- c("Low risk" = "#28a745", "Moderate risk" = "#fd7e14", "High risk" = "#dc3545")
    
    # Create the plot
    ggplot(plot_data, aes(x = Risk_Level, y = Count, fill = Risk_Level)) +
      geom_bar(stat = "identity", width = 0.6) +
      scale_fill_manual(values = risk_colors) +
      labs(
        title = "MI Risk Level Distribution",
        x = "Risk Categories",
        y = "Number of Diagnoses"
      ) +
      theme_minimal() +
      theme(
        plot.title = element_text(face = "bold", size = 18, hjust = 0.5),
        axis.title = element_text(size = 14),
        axis.text = element_text(size = 12),
        legend.position = "none",
        panel.grid.minor = element_blank(),
        panel.grid.major.x = element_blank()
      )
  })
}

# Run the application
shinyApp(ui = ui, server = server)