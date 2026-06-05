# ── Episodes ──────────────────────────────────────────────────────────────────

#' List Simpsons episodes
#'
#' Returns a page of episodes from The Simpsons API (768 episodes, 39 pages).
#' Filter by season with the `season` argument.
#'
#' @param page Integer. Which page to fetch (default 1).
#' @param season Integer or NULL. If provided, filters results to that season
#'   number client-side (the API does not support server-side season filtering).
#'   Requires `all_pages = TRUE` to be meaningful.
#' @param all_pages Logical. If `TRUE`, fetches every page and returns a single
#'   combined data frame. Default `FALSE`.
#' @return
#'   If `all_pages = FALSE`: a list with `$count`, `$pages`, and `$results`.
#'   If `all_pages = TRUE`: a tibble, optionally filtered to `season`.
#'
#' @examples
#' \dontrun{
#' # First page of all episodes
#' resp <- simpsons_episodes()
#' resp$results
#'
#' # All Season 1 episodes (fetches everything, then filters)
#' s1 <- simpsons_episodes(season = 1, all_pages = TRUE)
#'
#' # All episodes ever
#' all_eps <- simpsons_episodes(all_pages = TRUE)
#' }
#' @export
simpsons_episodes <- function(page = 1L, season = NULL, all_pages = FALSE) {
  if (all_pages) {
    all <- .simpsons_all_pages("episodes")
    if (!is.null(season)) all <- dplyr::filter(all, .data$season == !!season)
    return(all)
  }
  .simpsons_request("episodes", page = page)
}

#' Get a single episode by ID
#'
#' @param id Integer. The episode ID.
#' @return A list with all episode fields.
#'
#' @examples
#' \dontrun{
#' ep <- simpsons_episode(1)
#' ep$name
#' ep$synopsis
#' ep$airdate
#' }
#' @export
simpsons_episode <- function(id) {
  .simpsons_request(paste0("episodes/", id))
}
