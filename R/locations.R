# ── Locations ─────────────────────────────────────────────────────────────────

#' List Simpsons locations
#'
#' Returns a page of Springfield locations (477 total across 24 pages). Each
#' location has a name, town, use (e.g. "Residential", "Energy Source"), and
#' an image path.
#'
#' @param page Integer. Which page to fetch (default 1).
#' @param all_pages Logical. If `TRUE`, fetches all pages and returns a single
#'   combined data frame. Default `FALSE`.
#' @return
#'   If `all_pages = FALSE`: a list with `$count`, `$pages`, and `$results`.
#'   If `all_pages = TRUE`: a tibble of all locations.
#'
#' @examples
#' \dontrun{
#' resp <- simpsons_locations()
#' resp$results
#'
#' all_locs <- simpsons_locations(all_pages = TRUE)
#' dplyr::count(all_locs, use, sort = TRUE)
#' }
#' @export
simpsons_locations <- function(page = 1L, all_pages = FALSE) {
  if (all_pages) {
    return(.simpsons_all_pages("locations"))
  }
  .simpsons_request("locations", page = page)
}

#' Get a single location by ID
#'
#' @param id Integer. The location ID.
#' @return A list with all location fields.
#'
#' @examples
#' \dontrun{
#' evergreen <- simpsons_location(1)
#' evergreen$name   # "742 Evergreen Terrace"
#' evergreen$use    # "Residential"
#' }
#' @export
simpsons_location <- function(id) {
  .simpsons_request(paste0("locations/", id))
}
