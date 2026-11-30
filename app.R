library(shiny)

source("movie_data.R")
source("movie_recommendations.R")

load_error <- NULL
movies <- tryCatch(
  load_movies(),
  error = function(e) {
    load_error <<- conditionMessage(e)
    NULL
  }
)

genres <- character(0)
years <- integer(0)

if (!is.null(movies)) {
  genres <- sort(unique(trimws(unlist(strsplit(
    movies$genres[!is.na(movies$genres)],
    "|",
    fixed = TRUE
  )))))
  genres <- genres[nzchar(genres)]
  years <- sort(unique(movies$year), decreasing = TRUE, na.last = NA)
}

ui <- fluidPage(
  tags$head(
    tags$title("Movie Recommender"),
    tags$style(HTML("
      .movie-recommender {
        max-width: 1200px;
        margin: 32px clamp(0px, 3vw, 42px) 40px;
        color: #111;
      }

      .movie-recommender h1 {
        margin: 0 0 30px;
        font-size: 40px;
      }

      .movie-recommender .well {
        background: #f3f3f3;
        border-color: #ccc;
        box-shadow: none;
      }

      .movie-results h2 {
        margin: 6px 0 18px;
        font-size: 32px;
      }

      .movie {
        padding-bottom: 12px;
      }

      .movie + .movie {
        border-top: 1px solid #ddd;
        padding-top: 12px;
      }

      .movie h3 {
        margin: 0 0 10px;
      }

      .movie p {
        font-size: 16px;
      }

      @media (max-width: 767px) {
        .movie-recommender h1 {
          font-size: 32px;
        }
      }
    "))
  ),
  div(
    class = "movie-recommender",
    h1("Movie Recommender"),
    sidebarLayout(
      sidebarPanel(
        selectizeInput(
          "genre",
          "Genres",
          choices = genres,
          multiple = TRUE,
          width = "100%",
          options = list(placeholder = "Any genre", plugins = list("remove_button"))
        ),
        selectInput(
          "year",
          "Release year",
          choices = c("Any year" = "any", as.character(years)),
          selected = "any",
          width = "100%"
        ),
        sliderInput(
          "rating",
          "Minimum average rating",
          min = 0.5,
          max = 5,
          value = 3,
          step = 0.5,
          ticks = FALSE,
          width = "100%"
        ),
        actionButton("recommend", "Find movies", class = "btn-primary")
      ),
      mainPanel(
        div(
          class = "movie-results",
          h2("Recommendations"),
          uiOutput("movie_result"),
          p(class = "text-muted", "Data: MovieLens")
        )
      )
    )
  )
)

server <- function(input, output, session) {
  recommendation <- reactiveVal(NULL)

  observeEvent(input$recommend, {
    if (is.null(movies)) {
      recommendation(list(
        error = paste("Could not load the movie data:", load_error)
      ))
      return()
    }

    year <- if (is.null(input$year) || identical(input$year, "any")) {
      NULL
    } else {
      suppressWarnings(as.numeric(input$year))
    }

    result <- tryCatch(
      recommend_movies(
        movies,
        genre = input$genre,
        min_rating = input$rating,
        year = year
      ),
      error = function(e) e
    )

    if (inherits(result, "error")) {
      recommendation(list(error = conditionMessage(result)))
    } else {
      recommendation(list(movies = result))
    }
  })

  output$movie_result <- renderUI({
    result <- recommendation()

    if (is.null(result)) {
      return(p("Choose your filters and click Find movies."))
    }

    if (!is.null(result$error)) {
      return(p(class = "text-danger", role = "alert", result$error))
    }

    if (nrow(result$movies) == 0L) {
      return(p("No movies match those filters. Try changing the genre, year, or rating."))
    }

    tagList(lapply(seq_len(nrow(result$movies)), function(i) {
      movie_details(result$movies[i, , drop = FALSE])
    }))
  })
}

movie_details <- function(movie) {
  title <- if (is.na(movie$year)) movie$title else sprintf("%s (%d)", movie$title, movie$year)
  movie_genres <- if (is.na(movie$genres)) {
    "Not listed"
  } else {
    gsub("|", ", ", movie$genres, fixed = TRUE)
  }

  div(
    class = "movie",
    h3(title),
    p(
      paste("Genres:", movie_genres),
      tags$br(),
      sprintf("Average rating: %.2f / 5", movie$avg_rating)
    )
  )
}

shinyApp(ui, server)
