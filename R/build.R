# ==============================================================================
# R/build.R — everything you need to run this website from RStudio
#
# Open kwhitman-site.Rproj first, so the working directory is the project root.
# Then run the numbered blocks below. Nothing here needs to be run in order
# after the first time; day to day you will only use step 2.
# ==============================================================================


# --- 1. One-time setup --------------------------------------------------------
# Quarto itself ships with RStudio (v2022.07 and later). If check_setup() tells
# you it is missing, install it from https://quarto.org/docs/get-started/ and
# restart RStudio.

check_setup <- function() {
  ok <- TRUE

  if (!requireNamespace("quarto", quietly = TRUE)) {
    message("- installing the 'quarto' R package")
    install.packages("quarto")
  }

  path <- tryCatch(quarto::quarto_path(), error = function(e) NULL)
  if (is.null(path) || !nzchar(path)) {
    message("x Quarto CLI not found. Install it from https://quarto.org/docs/get-started/")
    ok <- FALSE
  } else {
    message("v Quarto CLI: ", path)
  }

  files <- c("_quarto.yml", "theme.scss", "R/site.R", "index.qmd")
  missing <- files[!file.exists(files)]
  if (length(missing)) {
    message("x Missing from the project root: ", paste(missing, collapse = ", "))
    message("  Are you sure the working directory is the project root? getwd() says: ", getwd())
    ok <- FALSE
  } else {
    message("v Project files present")
  }

  data_files <- list.files("data", pattern = "\\.csv$")
  message("v Data files: ", length(data_files), " (", paste(data_files, collapse = ", "), ")")

  if (!file.exists("assets/img/portrait.jpg")) {
    message("! No portrait at assets/img/portrait.jpg — the front page will show a grey circle")
  }

  invisible(ok)
}


# --- 2. Everyday use ----------------------------------------------------------
# preview() opens the site in the RStudio Viewer and rebuilds on every save.
# Leave it running while you edit. Stop it with the red stop button.

preview <- function() {
  quarto::quarto_preview()
}

# Build the whole site into _site/ without opening a preview.
build <- function() {
  quarto::quarto_render(as_job = FALSE)
  message("v Built into _site/. Open _site/index.html to check it.")
  invisible(TRUE)
}

# Build one page only. Much faster while you are iterating on a single page.
build_page <- function(page = "index.qmd") {
  quarto::quarto_render(input = page, as_job = FALSE)
}


# --- 3. Check the content before publishing -----------------------------------
# Reads every CSV through the same code the site uses and reports anything that
# will render badly: blank required fields, unfilled profile URLs, statuses that
# do not match a publication group.

audit <- function() {
  source("R/site.R")
  problems <- character(0)
  note <- function(...) problems <<- c(problems, paste0(...))

  pubs <- site_data("publications")
  for (i in seq_len(nrow(pubs))) {
    if (!has_text(pubs$title[i]))   note("publications row ", i, ": no title")
    if (!has_text(pubs$authors[i])) note("publications row ", i, ": no authors")
  }
  bad_status <- setdiff(unique(pubs$status), c("published", "revise", "inprep"))
  if (length(bad_status)) {
    note("publications: unrecognised status ", paste(shQuote(bad_status), collapse = ", "),
         " — these rows will not appear anywhere")
  }
  if (!any(is_yes(pubs$selected))) note("publications: nothing marked selected, so the front page will have an empty 'Selected work'")

  talks <- site_data("talks")
  bad_kind <- setdiff(unique(talks$kind), c("symposium", "talk", "poster"))
  if (length(bad_kind)) note("talks: unrecognised kind ", paste(shQuote(bad_kind), collapse = ", "))

  teach <- site_data("teaching")
  bad_teach <- setdiff(unique(teach$kind), c("ta", "lecture"))
  if (length(bad_teach)) note("teaching: unrecognised kind ", paste(shQuote(bad_teach), collapse = ", "))

  links <- site_data("links")
  blank <- links$label[!has_text(links$url)]
  if (length(blank)) note("links: no URL yet for ", paste(blank, collapse = ", "),
                          " — these show as dashed placeholders")

  # Count what a visitor will actually see.
  message("--- content ---")
  message("  publications  ", sum(pubs$status == "published"), " published, ",
          sum(pubs$status == "revise"), " under review, ",
          sum(pubs$status == "inprep"), " in preparation")
  message("  talks         ", nrow(talks))
  message("  awards        ", nrow(site_data("awards")))
  message("  positions     ", nrow(site_data("positions")))
  message("  service       ", nrow(site_data("service")))

  message("--- checks ---")
  if (!length(problems)) {
    message("  nothing to fix")
  } else {
    for (p in problems) message("  ! ", p)
  }
  invisible(problems)
}


# --- 4. Publish ---------------------------------------------------------------
# First time only: create an empty GitHub repository named
# <your-username>.github.io, then from the RStudio Terminal:
#
#   git init
#   git add .
#   git commit -m "First commit"
#   git branch -M main
#   git remote add origin https://github.com/<your-username>/<your-username>.github.io.git
#   git push -u origin main
#
# Then run publish() once. It creates a gh-pages branch, pushes the built site
# to it, and records the settings in _publish.yml so later runs need no input.

publish <- function() {
  quarto::quarto_publish_site(server = "gh-pages")
}

# If you would rather have GitHub build the site on every push, delete the call
# above and use the workflow in .github/workflows/publish.yml instead. In that
# case set Settings > Pages > Source to "GitHub Actions" in your repository.


# --- 5. Refresh the R script that renders content -----------------------------
# Handy while editing R/site.R: reload the functions without restarting R.

reload <- function() {
  source("R/site.R")
  message("v R/site.R reloaded")
}
