# Movie Recommendation Program Using R

## Purpose

This project takes a user-inputted filters, such as genre, minimum average rating, and an optional year filter, and gives the user a movie recommendation based on these filters. This project can be run both in an R session or by using R Shiny to open an interactive version of the program.

## R Installation and Usage

To install R, go to https://www.r-project.org/. This installation works for MacOS, UNIX, and Windows.

To run this project, the following commands need to be run in an R session:

`install.packages("dslabs")`

`install.packages("optparse")`

`install.packages("shiny")`

To open the project in R Shiny, simply run:

`shiny::runApp(".")`

## Movie dataset

The project uses GroupLens MovieLens Latest (Small), bundled with the R package [`dslabs`](https://search.r-project.org/CRAN/refmans/dslabs/html/movielens.html). In `dslabs` 0.9.1, the raw data contains 100,004 individual ratings from 0.5 to 5 stars. The prepared table contains 9,061 movies with release years spanning 1902–2016.

Install the dependency once with `install.packages("dslabs")`. Then run this from the project directory in an R session:

```r
source("movie_data.R")
movies <- load_movies()
head(movies)
```

The recommender and Shiny interface can use the same `load_movies()` function. It returns one row per `movieId`, sorted by ID.

| Column | Meaning |
| --- | --- |
| `movieId` | Unique MovieLens ID. Movie titles can repeat. |
| `title` | Movie title with outer whitespace removed. |
| `year` | Release year, or `NA` if unavailable. |
| `genres` | Genre names separated by `\|`, or `NA` if no genre is listed. |
| `avg_rating` | Mean of the movie's valid user ratings, on the original 0.5–5 scale. The value is kept at full precision for filtering. |

The loader ignores exact duplicate rating records, records without a movie ID, and missing or out-of-range ratings. It uses the metadata from the first row with a nonblank title for each movie. Movies without a usable title or any valid rating are omitted. A movie with an unknown genre or year can still appear when that filter is unset.

For example, movie ID `1` is **Toy Story** (1995), with genres `Adventure`, `Animation`, `Children`, `Comedy`, and `Fantasy` and an average rating of about `3.87`. Filters can split `movies$genres` into individual names with `strsplit(movies$genres, "|", fixed = TRUE)`.

## Filtering and recommendations

`filter_movies()` returns every matching row. `recommend_movie()` returns one row with the highest average rating, breaking ties by the lowest MovieLens ID. Both return an empty data frame with the same columns when no movies match. With no filters, all movies qualify.

Pass `NULL` to skip a filter. A blank genre also skips the genre filter. Genre matching is case-insensitive and checks individual genre names. The rating is an inclusive minimum from 0.5 to 5. The optional year filter matches an exact release year and accepts whole numbers within the input dataset's year range. Invalid rating or year values produce an error.

```r
source("movie_recommendations.R")

sample_movies <- data.frame(
  movieId = c(1L, 2L, 3L),
  title = c("Comedy Adventure", "Action Story", "Comedy Story"),
  year = c(1995L, 1999L, 1999L),
  genres = c("Adventure|Comedy", "Action", "Comedy"),
  avg_rating = c(3.5, 4.5, 4)
)

filter_movies(sample_movies, genre = "comedy")$movieId
# 1 3
recommend_movie(sample_movies, genre = "Comedy", min_rating = 4)$title
# "Comedy Story"
nrow(recommend_movie(sample_movies, genre = "Comedy", year = 1999, min_rating = 5))
# 0
```

The CLI uses the same functions. Install `optparse` once with `install.packages("optparse")`, then run from the project directory:

```sh
Rscript main.R --genre Comedy --rating 4 --year 1995
```


## Shiny Interface

We created an interactive movie recommendation app using R Shiny. Users can select a movie genre and minimum average rating to get a movie recommendation. The app displays the movie's title, release year, genres, and average rating.

Install Shiny once with `install.packages("shiny")`. Then run this from the project directory in an R session:

```r
shiny::runApp(".")
```

The interface uses the existing movie dataset and recommendation functions.

## Shiny Interface Testing

We manually tested the shiny interface to make sure that it is understandable and usable to any user. The tests covered opening the shiny interface, changing preferences, and receiving proper movie recommendations.

The tests found that running and using the interface was very easy and straightforward, given the commands in previous sections of this README, and changing any genre preferences was very fool-proof as the selection is a drop-down with all of the genres as a choice, rather than a typed input.

As for the movie recommendations, for every single genre selected, the given movie recommendation matches the expected result. Because every recommended movie has a rating of 5/5, the minimum average rating filter does not play a role in selecting the #1 recommended movie.

## Unit Testing

We added unit tests to check that the movie data preparation and recommendation functions work correctly. The tests cover genre filtering, minimum ratings, combined filters, missing data, invalid inputs, duplicate ratings, and cases where no movies match.

Run the tests from the project directory in an R session:

```r
source("tests/test_movie_logic.R")
```

All 24 unit tests passed during testing.

