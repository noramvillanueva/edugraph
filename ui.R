require(shiny)
require(visNetwork)
library(miniUI)
library(wesanderson)
library(shinythemes)
ui <- fluidPage(
  
  theme = shinytheme("superhero"),
  fluidRow(id = "title-row",
           column(10,
                  h1("Demo of content analysis"),
                  h3("Visualization index approach for Educational Resources"),
                  h3("Example using ", a("visNetwork R package", href = "https://datastorm-open.github.io/visNetwork/")),
                  div("Created by", a("Nora M. Villanueva",href = "http://noramvillanueva.github.io"), HTML("&bull;"),
                      em("nmvillanueva@uvigo.gal"),HTML("&bull;"), strong("14 November 2018")),
                  div("Intelligent Systems - Gradiant"),
                  hr()
                  
           )
  ),

  fluidRow(id = "app-content",
           column(3, wellPanel(
             class = "settings",
             h4(class = "settings-title", ""),
             
             selectInput(inputId = "kernel",
                         label = "Plot Style",
                         choices = c("By two columns" = "epanech", 
                                     "By interactions" = "gaussian",
                                     "Ordered" = "triang"),
                         selected= "triang"),
             selectInput(inputId = "type",
                         label = "Metrics",
                         choices = c("Total Visualization Index" = "total", 
                                     "Partial row-visualization Index" = "student",
                                     "Partial column-visualization Index" = "content"),
                         selected= "total"),
             verbatimTextOutput("metric")
           ),
           miniButtonBlock(
             actionButton(inputId ="sankey", 
                          label = "More Visualizations", 
                          icon = icon("fa fa-adjust", class = "fa-1x"))
           )          
           ),
           
           column(9,
                  visNetworkOutput("network")
           )
  )
  
)