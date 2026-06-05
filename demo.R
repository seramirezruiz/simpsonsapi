# simpsonsapi — live demo
# Automated Data Collection for Social Research | Session 3
# https://thesimpsonsapi.com/
#
# This script walks through the full API-wrapping workflow:
#   1. Look at what the raw httr2 call returns
#   2. See how the package wraps those calls
#   3. Do something analytically interesting with the data

# install.packages("pak")
# pak::pak("httr2", "dplyr", "ggplot2")

# ── 0. Load the package ────────────────────────────────────────────────────────
# devtools::load_all() simulates installing and attaching the package without
# actually writing to your library. It re-reads every file in R/ and makes all
# exported functions available — the standard workflow during package development.

devtools::load_all(".", quiet = TRUE)


# ── 1. The raw call — what the package is hiding ──────────────────────────────
# Before using the package, let's see exactly what httr2 does under the hood.
# This is what .simpsons_request("characters") compiles to:

library(httr2)

raw_resp <- request("https://thesimpsonsapi.com/api") |>
  req_url_path_append("characters") |>
  req_url_query(page = 1) |>
  req_user_agent("simpsonsapi R package (teaching example)") |>
  req_error(is_error = \(r) resp_status(r) >= 400) |>
  req_perform()

# Inspect the response object
raw_resp
resp_status(raw_resp)
resp_headers(raw_resp)

# Parse the body
body <- resp_body_json(raw_resp, simplifyVector = TRUE)
str(body, max.level = 1)    # count, next, prev, pages, results


# ── 2. Characters ─────────────────────────────────────────────────────────────

# One page (20 characters)
resp <- simpsons_characters()
resp$count    # total characters in the database
resp$pages    # how many pages at 20 per page
resp$results  # the data frame

# A single character — richer data
homer <- simpsons_character(1)
homer$name
homer$description
homer$phrases       # a list of catchphrases
homer$occupation

# Who works as what? Pull all characters and count occupations
all_chars <- simpsons_characters(all_pages = TRUE)   # ~60 API calls
dplyr::count(all_chars, occupation, sort = TRUE)

# Gender breakdown
dplyr::count(all_chars, gender)

# Age distribution
library(ggplot2)
all_chars |>
  dplyr::filter(!is.na(age), age > 0) |>
  ggplot(aes(x = age)) +
  geom_histogram(binwidth = 5, fill = "#FFD90F", color = "#1d375b") +
  labs(title = "Age distribution of Simpsons characters",
       x = "Age", y = "Count") +
  theme_minimal()


# ── 3. Episodes ───────────────────────────────────────────────────────────────

# All episodes from Season 1
# Note: the API has no server-side season filter, so the package fetches
# all pages and filters client-side — a common real-world situation.
s1 <- simpsons_episodes(season = 1, all_pages = TRUE)
s1[, c("name", "airdate", "synopsis")]

# A single episode — full synopsis
ep <- simpsons_episode(1)
ep$name
ep$synopsis

# Number of episodes per season
all_eps <- simpsons_episodes(all_pages = TRUE)
dplyr::count(all_eps, season, sort = FALSE) |>
  ggplot(aes(x = season, y = n)) +
  geom_col(fill = "#FFD90F", color = "#1d375b") +
  labs(title = "Episodes per season", x = "Season", y = "Count") +
  theme_minimal()


# ── 4. Locations ──────────────────────────────────────────────────────────────

# One page
simpsons_locations()$results

# A specific location
simpsons_location(1)   # 742 Evergreen Terrace
simpsons_location(2)   # Springfield Nuclear Power Plant

# What types of places are in Springfield?
all_locs <- simpsons_locations(all_pages = TRUE)
dplyr::count(all_locs, use, sort = TRUE)


# ── 5. Combining endpoints ────────────────────────────────────────────────────
# A research question: which episodes have the longest synopses?
# (synopsis length as a rough proxy for narrative complexity)

all_eps |>
  dplyr::mutate(synopsis_words = lengths(strsplit(synopsis, "\\s+"))) |>
  dplyr::arrange(dplyr::desc(synopsis_words)) |>
  dplyr::select(name, season, episode_number, synopsis_words) |>
  head(10)
