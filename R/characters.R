# ── Characters ────────────────────────────────────────────────────────────────

#' List Simpsons characters
#'
#' Returns a page of characters from The Simpsons API. Use `page` to navigate
#' through results (20 per page), or set `all_pages = TRUE` to collect
#' everything in one call (1 182 characters across 60 pages).
#'
#' @param page Integer. Which page to fetch (default 1).
#' @param all_pages Logical. If `TRUE`, fetches all pages and returns a single
#'   combined data frame. Overrides `page`. Default `FALSE`.
#' @return
#'   If `all_pages = FALSE`: a list with fields `$count`, `$pages`, and
#'   `$results` (a data frame of 20 characters).
#'   If `all_pages = TRUE`: a tibble of all characters.
#'
#' @examples
#' \dontrun{
#' # One page
#' resp <- simpsons_characters()
#' resp$results
#'
#' # All characters (takes a minute — 60 API calls)
#' all_chars <- simpsons_characters(all_pages = TRUE)
#' }
#' @export
simpsons_characters <- function(page = 1L, all_pages = FALSE) {
  if (all_pages) {
    return(.simpsons_all_pages("characters"))
  }
  .simpsons_request("characters", page = page)
}

#' Get a single character by ID
#'
#' Individual character records include extra fields not returned in list
#' results: `description`, `first_appearance_ep_id`, and `first_appearance_sh_id`.
#'
#' @param id Integer. The character ID (e.g. 1 = Homer Simpson).
#' @return A list with all character fields.
#'
#' @examples
#' \dontrun{
#' homer <- simpsons_character(1)
#' homer$name
#' homer$phrases
#' homer$description
#' }
#' @export
simpsons_character <- function(id) {
  .simpsons_request(paste0("characters/", id))
}
