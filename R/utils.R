# ── Internal helpers ──────────────────────────────────────────────────────────

#' Base URL for The Simpsons API
#' Centralising the URL here means we only change it in one place if it ever
#' moves.
.simpsons_base <- "https://thesimpsonsapi.com/api"

#' Build and fire a request to the Simpsons API
#'
#' This is the single internal function that all the public functions call.
#' It encodes the three-step httr2 pattern:
#'   1. Build the request (URL, headers, query params)
#'   2. Fire it
#'   3. Parse the response body as JSON
#'
#' @param path Character. Path appended to the base URL, e.g. "characters" or
#'   "characters/1".
#' @param ... Named arguments passed as URL query parameters via
#'   `httr2::req_url_query()`.
#' @return A list (parsed JSON). Either a paginated envelope with `$results`,
#'   `$count`, `$next`, `$prev`, and `$pages`, or a single named list for
#'   individual-resource endpoints.
#' @noRd
.simpsons_request <- function(path, ...) {
  httr2::request(.simpsons_base) |>
    # Append the resource path: base + "/" + path
    httr2::req_url_path_append(path) |>
    # Add query parameters — NULL values are automatically dropped by httr2
    httr2::req_url_query(...) |>
    # Identify the client to the server (good practice, mirrors robots.txt etiquette)
    httr2::req_user_agent("simpsonsapi R package (teaching example)") |>
    # Treat HTTP 4xx and 5xx as R errors so they surface clearly
    httr2::req_error(is_error = \(r) httr2::resp_status(r) >= 400) |>
    httr2::req_perform() |>
    # simplifyVector = TRUE turns arrays of JSON objects into data frames
    httr2::resp_body_json(simplifyVector = TRUE)
}

#' Collect all pages of a paginated endpoint
#'
#' The Simpsons API returns at most 20 records per page by default.
#' This helper keeps requesting the next page until `$next` is NULL,
#' then binds all results into a single data frame.
#'
#' @param path Character. Endpoint path (without base URL).
#' @param ... Query parameters forwarded to `.simpsons_request()`.
#' @return A tibble with all results.
#' @noRd
.simpsons_all_pages <- function(path, ...) {
  page   <- 1L
  result <- list()

  repeat {
    resp <- .simpsons_request(path, page = page, ...)
    result <- c(result, list(resp$results))
    if (is.null(resp[["next"]])) break
    page <- page + 1L
  }

  dplyr::bind_rows(result)
}
