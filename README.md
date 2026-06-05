# simpsonsapi <img src="https://thesimpsonsapi.com/favicon.ico" width="40" align="right"/>

An `httr2`-based R client for [The Simpsons API](https://thesimpsonsapi.com/) — a free, open, unauthenticated REST API covering characters, episodes, and locations from the show.

Built as a **teaching example** for the *Automated Data Collection for Social Science Research* workshop at EUI. The goal is to show students how to wrap a REST API with `httr2`: one internal request function, clean endpoint wrappers, pagination handling, and proper error propagation.

---

## Installation

```r
# Install from GitHub
remotes::install_github("seramirezruiz/simpsonsapi")
library(simpsonsapi)
```

---

## API overview

| Endpoint | Records | Pages (20/page) |
|:---|---:|---:|
| `/api/characters` | 1 182 | 60 |
| `/api/episodes` | 768 | 39 |
| `/api/locations` | 477 | 24 |

Base URL: `https://thesimpsonsapi.com/api`  
Authentication: none required.  
Full documentation: <https://thesimpsonsapi.com/>

---

## Usage

### Characters

```r
# One page of characters (20 results)
resp <- simpsons_characters()
resp$count    # total in database
resp$results  # data frame

# Fetch all characters at once (60 API calls)
all_chars <- simpsons_characters(all_pages = TRUE)
dplyr::count(all_chars, occupation, sort = TRUE)

# A single character — includes description and catchphrases
homer <- simpsons_character(1)
homer$name          # "Homer Simpson"
homer$occupation    # "Safety Inspector"
homer$phrases       # character vector of catchphrases
homer$description   # long biography string
```

### Episodes

```r
# One page of episodes
resp <- simpsons_episodes()
resp$results

# All Season 1 episodes
# Note: the API has no server-side season filter, so the package
# fetches all pages and filters client-side.
s1 <- simpsons_episodes(season = 1, all_pages = TRUE)

# All episodes
all_eps <- simpsons_episodes(all_pages = TRUE)

# A single episode
ep <- simpsons_episode(1)
ep$name      # "Simpsons Roasting on an Open Fire"
ep$synopsis  # full plot summary
ep$airdate   # "1989-12-17"
```

### Locations

```r
# One page of Springfield locations
resp <- simpsons_locations()
resp$results

# All locations
all_locs <- simpsons_locations(all_pages = TRUE)
dplyr::count(all_locs, use, sort = TRUE)   # Residential, Commercial, etc.

# A specific location
simpsons_location(1)   # 742 Evergreen Terrace
simpsons_location(2)   # Springfield Nuclear Power Plant
```

---

## How it works

The package is organised around a single internal request function that all the public wrappers call. Reading `R/utils.R` first gives you the full picture.

```r
# Everything reduces to this pattern:
httr2::request("https://thesimpsonsapi.com/api") |>
  httr2::req_url_path_append("characters") |>
  httr2::req_url_query(page = 1) |>
  httr2::req_user_agent("simpsonsapi R package") |>
  httr2::req_error(is_error = \(r) httr2::resp_status(r) >= 400) |>
  httr2::req_perform() |>
  httr2::resp_body_json(simplifyVector = TRUE)
```

Pagination is handled by `.simpsons_all_pages()`, which follows the `$next` field in each response until it is `NULL`, accumulating results with `dplyr::bind_rows()`.

---

## Package structure

```
simpsonsapi/
├── DESCRIPTION          package metadata and dependencies
├── NAMESPACE            exports and imports
├── R/
│   ├── utils.R          .simpsons_request() and .simpsons_all_pages()
│   ├── characters.R     simpsons_characters() and simpsons_character()
│   ├── episodes.R       simpsons_episodes() and simpsons_episode()
│   └── locations.R      simpsons_locations() and simpsons_location()
└── demo.R               annotated walkthrough for live teaching
```

---

## Notes

- **No authentication required** — no API key, no sign-up.
- **Season filtering** is done client-side: `simpsons_episodes(season = 1, all_pages = TRUE)` fetches all 39 pages and then filters to season 1. The API does not support a `?season=` query parameter.
- **Rate limits**: the API is publicly hosted and lightly rate-limited. `all_pages = TRUE` makes one request per page with no delay — add `Sys.sleep()` calls in `.simpsons_all_pages()` if you hit errors.
- **Image paths** (e.g., `portrait_path = "/character/1.webp"`) are relative. Prepend `https://thesimpsonsapi.com` to construct the full URL.

---

## Further reading

- [httr2 documentation](https://httr2.r-lib.org/)
- [httr2 vignette: wrapping APIs](https://httr2.r-lib.org/articles/wrapping-apis.html)
- [The Simpsons API](https://thesimpsonsapi.com/)

---

## Citation

If you use this package in teaching or research, please cite:

```
Ramirez-Ruiz, S. (2026). simpsonsapi: An R wrapper for The Simpsons API.
https://github.com/seramirezruiz/simpsonsapi
```
