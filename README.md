# Kathrine Whitman — academic website

A [Quarto](https://quarto.org) website, built and published from RStudio.

All content lives in the CSV files in `data/`. The R code in `R/site.R` turns
those into the HTML you see. **You edit spreadsheets, not markup.** The CV page
is generated from the same files as every other page, so the two cannot drift
out of step.

---

## First run

1. **Check Quarto is installed.** It ships with RStudio 2022.07 and later. Open
   `kwhitman-site.Rproj`, then in the console:

   ```r
   source("R/build.R")
   check_setup()
   ```

   If it reports the CLI missing, install it from
   <https://quarto.org/docs/get-started/> and restart RStudio.

2. **Add your photo.** Save a square image as `assets/img/portrait.jpg`. About
   600×600 is plenty; it displays at 168px. There is a grey placeholder there
   now so the layout renders before you swap it.

3. **Fill in your links.** Open `data/links.csv` and add the four missing URLs
   (Google Scholar, Bluesky, Knight-Hennessy, Stanford profile). Until you do,
   they render as dashed grey placeholders rather than dead links.

4. **Preview it.**

   ```r
   preview()
   ```

   The site opens in the Viewer pane and rebuilds every time you save a file.
   Leave it running while you work. Stop it with the red stop button.

---

## Day to day

```r
source("R/build.R")

preview()               # live preview, rebuilds on save
build()                 # build everything into _site/
build_page("cv.qmd")    # rebuild one page, much faster
audit()                 # check the data before publishing
publish()               # push the built site to GitHub Pages
```

`audit()` is worth running before every publish. It reads every CSV through the
same code the site uses and reports blank titles, unrecognised category values,
profile URLs you have not filled in, and a count of what a visitor will actually
see.

---

## Editing content

| To change | Edit |
| --- | --- |
| Publications | `data/publications.csv` |
| Talks and posters | `data/talks.csv` |
| Awards and fellowships | `data/awards.csv` |
| Research positions | `data/positions.csv` |
| Education | `data/education.csv` |
| Teaching and guest lectures | `data/teaching.csv` |
| Service and mentorship | `data/service.csv` |
| Community talks | `data/community.csv` |
| The timeline under your name | `data/timeline.csv` |
| Profile links | `data/links.csv` |
| About text, page introductions | the `.qmd` files |
| Colours, type, spacing | `theme.scss` |
| Navigation, site title, search | `_quarto.yml` |

Open the CSVs in Excel or Numbers if you like — just save as CSV, keep the
header row, and keep the file UTF-8.

### Fields that must match exactly

Three columns are read as categories. A typo means the row silently vanishes
from the site, which is what `audit()` is for.

- `publications.csv` → `status` must be `published`, `revise`, or `inprep`
- `talks.csv` → `kind` must be `symposium`, `talk`, or `poster`
- `teaching.csv` → `kind` must be `ta` or `lecture`

`selected` in `publications.csv` and `featured` in `awards.csv` take `TRUE` or
`FALSE`. Selected papers appear on the front page; featured awards get an ochre
mark in the margin.

In `positions.csv`, the `bullets` column holds several bullet points in one
cell, **separated by semicolons**. Do not use commas — the CSV needs those.

Type real punctuation into the CSVs — curly apostrophes, en dashes, accented
names. R converts them to HTML entities on the way out, so they display
correctly on every machine regardless of how your system is configured.

---

## Publishing to GitHub Pages

### Option A — publish from RStudio

Create an empty GitHub repository named `<your-username>.github.io`, then from
the RStudio Terminal:

```bash
git init
git add .
git commit -m "First commit"
git branch -M main
git remote add origin https://github.com/<your-username>/<your-username>.github.io.git
git push -u origin main
```

Then in the R console:

```r
publish()
```

That creates a `gh-pages` branch, pushes the built site to it, and records the
settings in `_publish.yml`. Later runs need no input. In your repository, set
**Settings → Pages → Source** to `Deploy from a branch`, branch `gh-pages`.

### Option B — let GitHub build it

`.github/workflows/publish.yml` rebuilds and deploys on every push to `main`.
Set **Settings → Pages → Source** to `GitHub Actions` and delete your local
`_site/` from version control. Useful if you want to edit a CSV directly on
github.com from a phone and have the site update itself.

### Before you publish

Change `site-url` in `_quarto.yml` to your real address. It drives the sitemap,
the canonical URLs and every social preview card, and search engines use it.

---

## How the site is put together

```
_quarto.yml          site config: navigation, search, metadata
theme.scss           the whole design system
index.qmd            about page
research.qmd         research programme and positions
publications.qmd     publications
talks.qmd            talks and posters
teaching.qmd         courses and guest lectures
awards.qmd           honours and awards
outreach.qmd         community talks, service, mentorship
cv.qmd               full CV, assembled from every data file
404.qmd              not-found page
R/site.R             the content engine — reads CSVs, writes HTML
R/build.R            check_setup, preview, build, audit, publish
data/*.csv           all content
assets/head.html     web fonts and metadata
assets/img/          portrait and favicon
assets/pdf/          drop Whitman_CV.pdf here for the CV download button
```

`R/site.R` uses base R only — no packages to install, nothing to break when a
dependency updates. The only requirement is the `quarto` R package, which
`check_setup()` installs for you.

### Design notes

The palette is verdigris and ochre on near-white: patina, what time does to
copper. Ochre has exactly one job — marking the present — and appears nowhere
else, which is why the "now" tick and the two featured awards catch your eye.

Type is in three roles. Newsreader (serif) for display and journal names, Karla
(sans) for body text, IBM Plex Mono for years, labels and data.

The timeline under your name is the signature element. Tick spacing is the real
interval between years, so the shape of the line is information: four
undergraduate years read as a long stretch, the 2019–2022 moves as a tight
cluster. Its right edge is always the current year, computed at render time, so
it extends itself as time passes. The same device, stood on end, becomes the
year column on every list page.

### Search

Quarto builds a full-text index over every rendered page at build time. Because
publications and talks are rendered to real HTML rather than loaded by script,
they are searchable and indexable by Google. The publications page also emits
`schema.org` metadata marking each item as a `ScholarlyArticle`.

---

## Troubleshooting

**A publication is missing.** Check its `status` spelling, then run `audit()`.

**A change to a CSV does not appear.** The preview watches `.qmd` files more
eagerly than data files. Save the relevant `.qmd`, or run `build()`.

**Fonts look wrong.** They load from Google Fonts, so the first render needs an
internet connection. Offline, the site falls back to Georgia and your system
sans-serif.

**`quarto_publish_site()` asks about a token.** Choose the GitHub Pages option
and let it use your existing `git` credentials. If it cannot find them, run
`usethis::create_github_token()`.
