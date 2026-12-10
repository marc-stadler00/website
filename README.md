# marcaurelstadler.ch: starter project

A personal Quarto website with two sections, **Travel** and **Data stories**, written in `.qmd` files and hosted free on GitHub Pages. The only running cost is the domain.

## Folder map

| Path | What it is |
|------|------------|
| `_quarto.yml` | Site settings: name, menu, theme. |
| `index.qmd` | Welcome page: short intro, the two sections, latest posts from each. |
| `travel/index.qmd` | Travel home: clickable world map, latest guides and trip reports. |
| `travel/guides/<name>/index.qmd` | One folder per guide, with its photos next to it. |
| `travel/trips/<year>-<name>/index.qmd` | Trip reports (older or story-style trips). |
| `travel/destinations/index.qmd` | Destinations: clickable world map + a section per region. |
| `travel/destinations/<country>/index.qmd` | Country page: your intro, cost per day, and every post tagged with that country. |
| `data/index.qmd` | Data stories listing. |
| `data/<name>/index.qmd` | One folder per data story, with its dataset next to it. |
| `about.qmd` | About page (photo, travel, research, links). |
| `_data/` | Your datasets for the travel section (the underscore keeps them off the website). |
| `_data/expenses.csv` | All expenses from all trips (one row per expense). |
| `_data/countries.csv` | Your country list: country, region, first visit, country page. |
| `_data/regions.csv` | Optional one- or two-sentence intro per region. |
| `R/costs.R` | `cost_table()` and `cost_chart()` used in guides. |
| `R/destinations.R` | World map, region sections and the country cost line. |
| `R/resize_photos.R` | Shrinks photos and strips GPS data before publishing. |
| `_templates/` | Copy these to start a new guide, trip report, country page or data story (not published). |
| `styles.scss` | Colours and fonts. |

URLs follow the folders: `travel/guides/uganda-without-a-tour/index.qmd` becomes `marcaurelstadler.ch/travel/guides/uganda-without-a-tour/`, and `data/turnout-by-canton/index.qmd` becomes `marcaurelstadler.ch/data/turnout-by-canton/`.

---

## Setup on Windows (about 1 to 2 hours, once)

### 1. Install the tools

1. **Quarto:** download the Windows installer from <https://quarto.org/docs/get-started/> and install it (RStudio ships with an older copy; the installer gives you the current one).
2. **Git for Windows:** <https://git-scm.com/download/win>, accept all defaults.
3. Restart RStudio. In the **Terminal** tab (not Console) check both work:
   ```
   quarto --version
   git --version
   ```
4. In the RStudio **Console**, install the R packages:
   ```r
   install.packages(c("dplyr", "readr", "ggplot2", "knitr", "rmarkdown",
                      "here", "countrycode", "maps", "magick",
                      "usethis", "gitcreds", "plotly"))
   ```

### 2. Open and preview the site

1. Unzip this folder somewhere simple, e.g. `C:\Users\<you>\website`.
2. Double-click `website.Rproj` to open it in RStudio.
3. In the **Terminal** tab run:
   ```
   quarto preview
   ```
   A browser tab opens with your site. It reloads every time you save a `.qmd` file. Stop it with `Ctrl + C`.

### 3. Put it on GitHub

In the RStudio **Console**:

```r
usethis::use_git_config(user.name = "Marc Stadler", user.email = "<the email of your GitHub account>")
usethis::create_github_token()   # opens GitHub; keep the defaults, click "Generate token", copy it
gitcreds::gitcreds_set()         # paste the token when asked
usethis::use_git()               # say yes to commit, then yes to restart
usethis::use_github(private = FALSE)  # creates github.com/<you>/website and pushes
```

The repository must be **public** for free GitHub Pages and for comments.

### 4. Publish

In the **Terminal**:

```
quarto publish gh-pages
```

Answer `Y`. It builds the site and pushes it to a `gh-pages` branch.

> Because the `CNAME` file is already in the project, GitHub will send visitors straight to `marcaurelstadler.ch`. Add the DNS entries from step 6 at Infomaniak **before or right after** this first publish; until DNS is live (a few hours), the site won't load.

Run the same command every time you want to publish changes.

> First time only: on GitHub open your repository > **Settings** > **Pages** and check that "Source" is **Deploy from a branch**, branch **gh-pages**, folder **/ (root)**.

### 5. Save your work (source files)

Publishing doesn't save your `.qmd` files on GitHub. Do that from the **Git** tab in RStudio: tick the changed files > **Commit** > write a short message > **Push**. Habit: commit + push, then `quarto publish gh-pages`.

### 6. Connect your domain (marcaurelstadler.ch at Infomaniak)

The `CNAME` file and `site-url` in `_quarto.yml` are already set to `marcaurelstadler.ch`.

1. Infomaniak Manager > **Domains** > `marcaurelstadler.ch` > **DNS Zone** (left menu).
2. **Delete** any existing A, AAAA or CNAME entries whose source is empty/`@` or `www` (Infomaniak may have added parking ones). **Don't touch** the MX, TXT (SPF), DKIM or other mail entries: those run your kSuite mailbox.
3. **Add entry** four times, type **A**, source empty, targets:
   `185.199.108.153`, `185.199.109.153`, `185.199.110.153`, `185.199.111.153`
4. **Add entry**, type **CNAME**, source `www`, target `<your-github-name>.github.io`
5. GitHub > repository > **Settings** > **Pages** > Custom domain: `marcaurelstadler.ch` > Save. When the DNS check passes, tick **Enforce HTTPS** (DNS can take a few hours, at most 48, and the certificate up to a day).
6. Run `quarto publish gh-pages` again.

Optional but recommended: GitHub > your profile **Settings** > **Pages** > **Add a domain** to verify `marcaurelstadler.ch`. GitHub shows a TXT record to add at Infomaniak the same way; it stops anyone else from using your domain on GitHub.

Current values: [GitHub's custom domain guide](https://docs.github.com/en/pages/configuring-a-custom-domain-for-your-github-pages-site), [Infomaniak: edit a DNS zone](https://www.infomaniak.com/en/support/faq/2000/modify-a-dns-zone-simple-mode-for-a-domain-managed-by-infomaniak).

### 7. Turn on comments (giscus, free)

1. GitHub > repository > **Settings** > **General** > tick **Discussions**.
2. Install the giscus app on the repository: <https://github.com/apps/giscus>.
3. In the repository's **Discussions** tab, create a category called `Comments` (type: Announcement, so only giscus creates threads).
4. In `travel/guides/_metadata.yml`, `travel/trips/_metadata.yml` and `data/_metadata.yml`, uncomment the `comments:` lines and put in your GitHub name.
5. Publish again. Readers need a GitHub account to comment.

---

## Everyday workflow: a new travel guide

1. Copy `_templates/guide-template.qmd` to `travel/guides/<short-name>/index.qmd` (lowercase, dashes, no dates: `armenia-overland-from-georgia`).
2. Resize photos into that folder:
   ```r
   source("R/resize_photos.R")
   resize_photos("C:/Users/<you>/Pictures/Armenia", "travel/guides/armenia-overland-from-georgia")
   ```
   Pick one as `cover.jpg`.
3. Add the trip's expenses to `_data/expenses.csv` (see below) and set `trip <- "armenia-2026"` in the post.
4. Write, with `quarto preview` running.
5. Commit + push, then `quarto publish gh-pages`.

Insert a photo with: `![Caption text](photo-name.jpg)`

### Embed a YouTube video

Put this on its own line in the post (replace the ID):

```
{{< video https://www.youtube.com/watch?v=VIDEO_ID >}}
```

### Expense data format

`_data/expenses.csv`, one row per expense:

| Column | Example | Notes |
|--------|---------|-------|
| `trip` | `uganda-2026` | Same ID you use in the post. |
| `date` | `2026-03-04` | YYYY-MM-DD |
| `country` | `Uganda` | |
| `category` | `Transport` | One of: Transport, Accommodation, Food, Visa & fees, Activities & entry, SIM & internet, Other |
| `description` | `Bus Kampala to Fort Portal` | |
| `amount_local` | `35000` | |
| `currency_local` | `UGX` | |
| `amount_usd` | `9.40` | Converted at the rate on the day (your app may do this). |

Once you know what your expense app exports, we can write a small R script that converts its export into this format automatically.

Delete the `example-trip` rows, `travel/guides/example-guide/`, `travel/trips/example-trip-report/` and `data/example-story/` once your first real posts exist. The sample rows are tagged Uganda so the Uganda country page has something to show; your real Uganda data replaces them.

### How the site fits together

Travel map → Destinations (map + regions) → country page → guides and trip reports → back via the breadcrumb line at the top of each guide. The glue is that the **same country and region names** appear in three places:

1. `_data/countries.csv`: `country` and `region` columns.
2. Each post's `categories:` (e.g. `[Uganda, East Africa, Guide]`).
3. The country page's `include: categories:` line.

Keep them spelled identically and everything links up by itself.

### Countries list

`_data/countries.csv`, one row per country:

| Column | Example | Notes |
|--------|---------|-------|
| `country` | `Uganda` | Standard English name; `countrycode` matches it to the map. |
| `region` | `East Africa` | Your own travel regions; each becomes a section on the Destinations page. |
| `first_visit` | `2026` | Optional. |
| `page` | `uganda` | Folder name in `travel/destinations/` once that country has a page; empty until then. |

Add a row whenever you visit somewhere new.

### A new country page

1. Copy `_templates/country-template.qmd` to `travel/destinations/<country>/index.qmd` (lowercase, dashes).
2. Replace every `TODO Country` and write the two or three intro sentences.
3. Put the folder name in the `page` column of `_data/countries.csv`. The country turns dark and clickable on the map.

Write a country page once a country has at least one guide or trip report.

### When a change doesn't show up

Guides use `freeze: auto`: their R code only re-runs when that post's `.qmd` changes. If you change `_data/expenses.csv` or a file in `R/`, re-render the affected post on its own (`quarto render travel/guides/<name>/index.qmd`), which always re-runs it. The Travel home page and destination pages re-run on every render, so new countries show up automatically.

## Everyday workflow: a new data story

1. Copy `_templates/data-story-template.qmd` to `data/<short-name>/index.qmd`.
2. Put the dataset in the same folder (or read it from a URL in the code) and say where it comes from in "The data".
3. Static charts: plain `ggplot()`. Interactive: build the ggplot, then `plotly::ggplotly(p, tooltip = "text")` (hover labels, zoom). Maps of cantons or municipalities: ask me, we'll pick the lightest option for the story.
4. The R code is folded under each chart automatically (`data/_metadata.yml`), so readers can check your work.
5. Lead with the finding, not the method. Commit + push, then `quarto publish gh-pages`.
