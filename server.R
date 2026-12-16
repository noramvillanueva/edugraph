require(shiny)
require(visNetwork)
require(dplyr)

server <- function(input, output) {
  
   
  output$distPlot1 <- renderPlot({ 
      if(input$kernel =="triang"){
        colonCSm <- data.nicaragua
      }
      bandas <- TRUE
      fit <- survfit(Surv(time, status) ~ factor(nodes), 
                     data = colonCSm[colonCSm$nodes == input$type,])
      return(autoplot(fit, conf.int= bandas, censor = FALSE))
      
  })
  
  # hide the loading message
  shinyjs::hide("loading-content", TRUE, "fade")
  
  
  # Analytics 
  Nx <- 6 #student
  Ny <- 5 #items


  Source <- c(1,1, 2, 2, 3, 3, 3, 3, 4, 5, 6,      7, 8,  9, 10, 11)
  Target <- c(7, 8, 8, 7, 7, 9, 8, 10, 7, 10, 0,    0, 0, 0,0, 0 ) 
  name <- c("Student 1", "Student 2", "Student 3", "Student 4",
            "Student 5", "Student 6", "Activity 1", "Activity 2",
            "Activity 3", "Activity  5", "Activity 4")

  edges <- data.frame(from = Source, to = Target)
 
  myhighlight <- c(rep(NA, 5), "red", rep(NA, 4),"red" )
  
  nodes <- data.frame(id = 1:length(name),  
                      color.background =  c("darkred", "darkred", "darkred","darkred","darkred", 
                                            "lightpink",  "grey", "grey", "grey", "grey", "lightgrey"),
                      color.highlight.background = myhighlight,
                     label = name
  )
  
  lD <- (sum(edges$to > 6  & edges$from < 7) )/(Nx*Ny)
  
  
  ## Metrica 2: Partial row - visualization index. Rate of student visualization
  lxi <-  edges %>% 
    count(from) %>% 
    filter(from < 7) %>% 
    mutate(value = n/Nx)
  
  # metrica 3: TODO
  lyj <-  edges %>% 
    filter(from<6 ) %>%
    count(to)  %>% 
    add_row(to = 11, n = 0)%>%
    mutate(value = n/Ny)
  
  
  output$network <- renderVisNetwork({

    # sencillo pero interactivo
    ###############################################

    if(input$kernel == "triang"){
    
      
      visNetwork(nodes, edges, width = "100%") %>% 
        visNodes(shapeProperties = list(useBorderWithImage = TRUE),
                 font = list(size = 18, color = '#FFFFFF')) %>% # esto metido nuevo
        visEdges(shadow = TRUE,
                 arrows =list(to = list(enabled = TRUE, scaleFactor = 2)),
                 color = list(color = "lightblue", highlight = "red")) %>%
        visOptions(highlightNearest = TRUE) %>%
        visLayout(randomSeed = 300716)
    }else{
      if(input$kernel == "epanech"){
        metodo <- 'directed'
      }
      
      if(input$kernel == "gaussian"){
        metodo <- 'hubsize'
      }
      
      visNetwork(nodes, edges, width = "100%") %>% 
        visNodes(shapeProperties = list(useBorderWithImage = TRUE),
                 font = list(size = 18, color = '#FFFFFF')) %>%
        visEdges(shadow = TRUE,
                 arrows =list(to = list(enabled = TRUE, scaleFactor = 2)),
                 color = list(color = "lightblue", highlight = "red")) %>%
        visOptions(highlightNearest = TRUE) %>%
        visHierarchicalLayout(direction = "LR", sortMethod = metodo) %>% 
        visLayout(randomSeed = 300716)
    }
  })

  
  output$metric <- renderText({
    if(input$type == "total"){
      #paste0("Total visualization index is the rate", "  of resources that have been visited:",
      paste0(##"lD = ",
            as.character(round(lD,digits = 2)*100),"%")
    } else if(input$type == "student"){
      aux <-   round(lxi$value,digits = 2)*100
      paste0("Student 5: ", as.character(aux[5]),"%" )   ##"Partial row-visualization Index is the rate of resources that have been visited by the student: ",
    } else if(input$type == "content"){
      aux <-   round(lyj$value,digits = 2)*100
      paste("Activity 1: ", as.character(aux[1]),"%") #"Partial column-visualization Index is the rate of students that have been visited the resource:",
    }
  })

  
}


