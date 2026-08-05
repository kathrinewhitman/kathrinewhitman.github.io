# Kathrine Whitman — academic website

A [Quarto](https://quarto.org) website, edited in RStudio and published to
<https://kathrinewhitman.github.io>.

Most content lives in the CSV files in `data/`. The R code in `R/site.R` turns
those into the HTML you see. **You edit spreadsheets, not markup.** The CV page
is generated from the same files as every other page, so the two cannot drift
out of step.

---

## Day to day

Open `kwhitman-site.Rproj` first, so the working directory is the project root.

```r
source("R/build.R")

preview()               # live preview, rebuilds on save
build()                 # build everything into _site/
build_page("cv.qmd")    # rebuild one page, much faster
audit()                 # check the data before publishing
check_setup()           # confirm Quarto and the project files are in place
```

`audit()` is worth running before every push. It reads every CSV through the
same code the site uses and reports blank titles, unrecognised category values,
profile URLs you have not filled in, and a count of what a visitor will see.

**If an edit does not appear**, the render probably failed rather than
succeeded-with-no-effect — a failed render leaves `_site/` untouched, which
looks identical to "nothing changed". Check the Render pane for red text, and
hard-refresh the browser (`Cmd+Shift+R`) before concluding the edit was wrong.
Edits to `R/site.R` and the CSVs do not always wake the preview's file watcher;
save a `.qmd` or run `build()` to force it.

---

## Editing content

| To change | Edit |
| --- | --- |
| Publications | `data/publications.csv` |
| Conference talks and posters | `data/talks.csv` |
| Awards and fellowships | `data/awards.csv` |
| Research positions | `data/positions.csv` |
| Education | `data/education.csv` |
| Teaching and guest lectures | `data/teaching.csv` |
| Service and mentorship | `data/service.csv` |
| Community talks | `data/community.csv` |
| Profile links / front-page buttons | `data/links.csv` |
| About text, page headings | the `.qmd` files |
| The Interests list | the vectors in `render_interests()`, `R/site.R` |
| Colours, type, spacing, photo size | `theme.scss` |
| Navigation, site title, footer, search | `_quarto.yml` |

Open the CSVs in Excel or Numbers if you like — just save as CSV, keep the
header row, and keep the file UTF-8.

### Fields that must match exactly

Three columns are read as categories. A typo means the row silently vanishes
from the site, which is what `audit()` is for.

- `publications.csv` → `status` must be `published`, `revise`, or `inprep`
- `talks.csv` → `kind` must be `symposium`, `talk`, or `poster`
- `teaching.csv` → `kind` must be `ta` or `lecture`

`featured` in `awards.csv` takes `TRUE` or `FALSE`; featured awards get an ochre
mark in the margin.

In `positions.csv`, the `bullets` column holds several bullet points in one
cell, **separated by semicolons**. Do not use commas — the CSV needs those.

Type real punctuation into the CSVs — curly apostrophes, en dashes, accented
names. R converts them to HTML entities on the way out, so they display
correctly on every machine regardless of how your system is configured.

### Images and the CV PDF

Quarto only copies files it can see referenced, so a filename mismatch shows up
as a broken image *and* a file missing from the built site. The portrait is set
by the `photo =` line in `index.qmd`; `check_setup()` verifies that file exists.
The CV download button expects `assets/pdf/Whitman_CV.pdf` — the front-page `cv`
button points at the same file.

---

## Publishing

`.github/workflows/publish.yml` rebuilds and deploys on every push to `main`.
**Settings → Pages → Source** must be set to `GitHub Actions`.

1. Save your edits and check them with `preview()`.
2. In GitHub Desktop, tick the changed files (including any **new** ones — Git
   does not track a file until you do), write a summary, **Commit to main**.
3. **Push origin.** The site updates a couple of minutes later.

Do not use `quarto::quarto_publish_site()`. It deploys from a `gh-pages` branch
and would fight with the workflow above.

**To take the site offline while you work**, make the repository private
(Settings → Danger Zone → Change visibility). Pages requires a public repo on
the free plan, so the site 404s until you make it public again — and pushes stay
invisible in the meantime. Nothing is deleted.

---

## How the site is put together

```
_quarto.yml          site config: navigation, search, footer, metadata
theme.scss           the whole design system
index.qmd            about page
publications.qmd     publications (the "research" tab points here)
teaching.qmd         courses and guest lectures
outreach.qmd         community talks, service, mentorship
cv.qmd               full CV, assembled from every data file
404.qmd              not-found page
R/site.R             the content engine — reads CSVs, writes HTML
R/build.R            check_setup, preview, build, build_page, audit
data/*.csv           all content
assets/head.html     web fonts and metadata
assets/img/          portrait and favicon
assets/pdf/          Whitman_CV.pdf, for the CV download button
```

`R/site.R` uses base R only — no packages to install, nothing to break when a
dependency updates. The only requirement is the `quarto` R package, which
`check_setup()` installs for you. The GitHub Actions workflow additionally
installs `knitr` and `rmarkdown`, which Quarto's knitr engine needs to execute
the R chunks on a bare runner.

### Design notes

The palette is verdigris and ochre on near-white: patina, what time does to
copper. Ochre has exactly one job — marking what matters most — and appears
almost nowhere else, which is why the featured awards catch your eye.

Type is in three roles. Newsreader (serif) for display and journal names, Karla
(sans) for body text, IBM Plex Mono for years, labels and data.

Every list page uses the same device: a monospaced year column in the left
gutter with a hairline rule down the content, so publications, talks, teaching
and awards all scan the same way. On narrow screens the year moves above its
entry rather than beside it.

### Search

Quarto builds a full-text index over every rendered page at build time. Because
publications are rendered to real HTML rather than loaded by script, they are
searchable and indexable by Google. The publications page also emits
`schema.org` metadata marking each item as a `ScholarlyArticle`.

---

## Troubleshooting

**A publication is missing.** Check its `status` spelling, then run `audit()`.

**A change does not appear.** See "If an edit does not appear" above.

**Fonts look wrong.** They load from Google Fonts, so the first render needs an
internet connection. Offline, the site falls back to Georgia and your system
sans-serif.
