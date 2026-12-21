# Build a standalone, bilingual CV from the repository's YAML data.
# Usage: Rscript R/build_cv.R --profile international --lang es --mode draft --format html

args <- commandArgs(trailingOnly = TRUE)
option <- function(name, default) {
  prefix <- paste0("--", name, "=")
  hit <- grep(paste0("^", prefix), args, value = TRUE)
  if (length(hit)) return(sub(prefix, "", hit[[1]], fixed = TRUE))
  at <- match(paste0("--", name), args)
  if (!is.na(at) && length(args) >= at + 1L) return(args[[at + 1L]])
  default
}

profile_id <- option("profile", "international")
lang <- option("lang", "en")
mode <- option("mode", "draft")
output_format <- option("format", "html")
out_dir <- option("out", "build")

if (!lang %in% c("en", "es")) stop("--lang must be 'en' or 'es'.", call. = FALSE)
if (!mode %in% c("draft", "confirmed")) stop("--mode must be 'draft' or 'confirmed'.", call. = FALSE)
valid_profiles <- tools::file_path_sans_ext(basename(list.files("profiles", pattern = "\\.yml$")))
if (!profile_id %in% valid_profiles) stop("Unknown profile. Available: ", paste(valid_profiles, collapse = ", "), call. = FALSE)
if (!output_format %in% c("html", "all")) stop("--format must be 'html' or 'all'.", call. = FALSE)
if (!requireNamespace("yaml", quietly = TRUE)) {
  stop("Package 'yaml' is required. Install it with install.packages('yaml').", call. = FALSE)
}

read_yaml <- function(path) {
  if (!file.exists(path)) stop("Missing input file: ", path, call. = FALSE)
  yaml::read_yaml(path)
}
master <- read_yaml("data/master.yml")
experience <- read_yaml("data/experience.yml")$experience
education <- read_yaml("data/education.yml")$education
publications <- read_yaml("data/publications.yml")$publications
awards <- read_yaml("data/awards.yml")$awards
translations <- read_yaml("data/translations.yml")
profile_path <- file.path("profiles", paste0(profile_id, ".yml"))
profile <- read_yaml(profile_path)$profile

localized <- function(x, language = lang, fallback = NULL) {
  if (is.null(x) || !length(x)) return(fallback %||% "")
  if (is.list(x) && !is.null(names(x))) {
    value <- x[[language]]
    if (is.null(value)) value <- x[["en"]]
    if (is.null(value)) value <- fallback
    if (is.null(value)) return("")
    return(as.character(value[[1]]))
  }
  as.character(x[[1]])
}
`%||%` <- function(x, y) if (is.null(x) || !length(x)) y else x
tr <- function(section, key, fallback = "") {
  localized(translations[[lang]][[section]][[key]], fallback = fallback)
}

escape_html <- function(x) {
  x <- as.character(x %||% "")
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  x <- gsub(">", "&gt;", x, fixed = TRUE)
  x <- gsub('"', "&quot;", x, fixed = TRUE)
  x <- gsub("'", "&#39;", x, fixed = TRUE)
  x
}

translation_for <- function(section, id) {
  translations[[lang]][[section]][[id]] %||% list()
}
field <- function(record, name, section = NULL) {
  override <- if (!is.null(section)) translation_for(section, record$id)[[name]] else NULL
  if (!is.null(override)) return(localized(override))
  localized(record[[name]])
}

is_allowed <- function(record) {
  if (!identical(record$visibility, "public")) return(FALSE)
  if (mode == "confirmed") return(identical(record$status, "confirmado"))
  record$status %in% c("confirmado", "documentado_no_verificado", "por_verificar")
}

include_ids <- function(section) {
  ids <- profile$include[[section]]
  if (is.null(ids)) character() else as.character(unlist(ids, use.names = FALSE))
}
select_records <- function(records, section) {
  ids <- include_ids(section)
  records[vapply(records, function(x) x$id %in% ids && is_allowed(x), logical(1))]
}

status_label <- if (identical(mode, "draft")) tr("labels", "draft") else tr("labels", "verified")
identity_value <- function(key) {
  item <- master$identity[[key]]
  if (is.null(item) || !identical(item$visibility, "public")) return("")
  if (mode == "confirmed" && !identical(item$status, "confirmado")) return("")
  if (mode == "draft" && !item$status %in% c("confirmado", "documentado_no_verificado", "por_verificar")) return("")
  override <- translations[[lang]]$identity[[key]]
  if (!is.null(override)) return(localized(override))
  localized(item$value)
}

professional_name <- identity_value("professional_name")
if (!nzchar(professional_name)) professional_name <- identity_value("full_name")
if (!nzchar(professional_name)) professional_name <- if (lang == "es") "Nombre pendiente de confirmar" else "Name to be confirmed"
if (mode == "confirmed" && identical(professional_name, if (lang == "es") "Nombre pendiente de confirmar" else "Name to be confirmed")) {
  stop("Confirme el nombre preferido en data/master.yml antes de generar una versión de envío.", call. = FALSE)
}
email <- identity_value("email")
website <- identity_value("website")
github <- identity_value("github")
location <- identity_value("location")

safe_link <- function(label, url) {
  if (!nzchar(url) || !grepl("^https://", url, ignore.case = TRUE)) return("")
  paste0('<a href="', escape_html(url), '">', escape_html(label), '</a>')
}
contact_items <- character()
if (nzchar(email)) contact_items <- c(contact_items, paste0('<a href="mailto:', escape_html(email), '">', escape_html(email), '</a>'))
if (nzchar(website)) contact_items <- c(contact_items, safe_link(tr("labels", "website", "Website"), website))
if (nzchar(github)) contact_items <- c(contact_items, safe_link("GitHub", github))
if (nzchar(location)) contact_items <- c(contact_items, escape_html(location))

render_bullets <- function(x, language = lang) {
  values <- unlist(x[[language]] %||% x[["en"]] %||% character(), use.names = FALSE)
  if (!length(values)) return("")
  paste0("<ul>", paste0("<li>", escape_html(values), "</li>", collapse = ""), "</ul>")
}
render_experience <- function(record) {
  dates <- paste(c(record$start %||% "", record$end %||% tr("labels", "present")), collapse = " – ")
  dates <- gsub("^ – | – $", "", dates)
  place <- field(record, "location", "experience")
  org <- field(record, "organization", "experience")
  role <- field(record, "role", "experience")
  highlights <- render_bullets(record$highlights)
  paste0('<article><h3>', escape_html(role), '</h3><p class="meta">', escape_html(org),
         if (nzchar(place)) paste0(' · ', escape_html(place)) else "",
         if (nzchar(dates)) paste0(' · ', escape_html(dates)) else "",
         '</p>', highlights, '</article>')
}
render_education <- function(record) {
  place <- field(record, "location", "education")
  paste0('<article><h3>', escape_html(field(record, "qualification", "education")), '</h3><p class="meta">',
         escape_html(field(record, "institution", "education")),
         if (nzchar(place)) paste0(' · ', escape_html(place)) else "",
         if (!is.null(record$year)) paste0(' · ', escape_html(record$year)) else "",
         '</p>', if (!is.null(record$thesis)) paste0('<p>', escape_html(field(record, "thesis", "education")), '</p>') else "", '</article>')
}
render_publication <- function(record) {
  citation <- paste(na.omit(c(record$venue, record$year)), collapse = " · ")
  doi <- if (!is.null(record$doi) && nzchar(record$doi)) {
    paste0(' <a href="https://doi.org/', escape_html(record$doi), '">DOI</a>')
  } else ""
  paste0('<article><h3>', escape_html(record$title), '</h3><p class="meta">', escape_html(citation), doi, '</p></article>')
}
render_award <- function(record) {
  desc <- field(record, "description", "awards")
  org <- field(record, "organization", "awards")
  paste0('<article><h3>', escape_html(field(record, "name", "awards")), '</h3><p class="meta">',
         escape_html(paste(na.omit(c(org, record$year)), collapse = " · ")), '</p>',
         if (nzchar(desc)) paste0('<p>', escape_html(desc), '</p>') else "", '</article>')
}

profile_name <- localized(profile$label)
summary <- localized(profile$summary)
skills <- unlist(profile$skills[[lang]] %||% profile$skills[["en"]] %||% character(), use.names = FALSE)
language_records <- Filter(is_allowed, master$languages %||% list())
sections <- list(
  experience = select_records(experience, "experience"),
  education = select_records(education, "education"),
  publications = select_records(publications, "publications"),
  awards = select_records(awards, "awards")
)
if (identical(mode, "confirmed") && sum(vapply(sections, length, integer(1))) == 0L) {
  stop("No hay registros confirmados para este perfil. Revise los datos y marque solo los verificados como status: confirmado.", call. = FALSE)
}
render_collection <- function(records, label, renderer) {
  if (!length(records)) return("")
  paste0('<section><h2>', escape_html(label), '</h2>', paste(vapply(records, renderer, character(1)), collapse = ""), '</section>')
}
render_languages <- function(records) {
  if (!length(records)) return("")
  items <- vapply(records, function(record) {
    paste0('<li>', escape_html(localized(record$name)), ': ', escape_html(localized(record$proficiency)), '</li>')
  }, character(1))
  paste0('<section><h2>', escape_html(tr("labels", "languages")), '</h2><ul>', paste(items, collapse = ""), '</ul></section>')
}

banner <- paste0('<div class="notice">', escape_html(status_label),
                 if (mode == "draft") paste0('<br>', escape_html(tr("labels", "status_note"))) else "", '</div>')
html <- paste0(
  '<!doctype html><html lang="', lang, '"><head><meta charset="utf-8">',
  '<meta name="viewport" content="width=device-width, initial-scale=1">',
  '<title>', escape_html(professional_name), ' — ', escape_html(tr("labels", "cv")), '</title>',
  '<style>body{font:16px/1.55 Arial,sans-serif;color:#243247;max-width:900px;margin:2rem auto;padding:0 1.25rem}h1{color:#12365a;margin-bottom:.2rem}h2{color:#176b78;border-bottom:2px solid #d7e5e8;padding-bottom:.25rem;margin-top:1.8rem}h3{margin-bottom:0;color:#183d60}article{margin:1rem 0;break-inside:avoid}.meta{color:#536577;margin:.2rem 0 .45rem}.notice{background:#fff3cd;border-left:5px solid #e0a800;padding:.75rem;margin:1rem 0}a{color:#126782}ul{margin:.4rem 0;padding-left:1.25rem}footer{border-top:1px solid #ddd;margin-top:2rem;padding-top:.8rem;color:#667}@media print{body{max-width:none;margin:0;padding:0;font-size:10.5pt}.notice{print-color-adjust:exact;-webkit-print-color-adjust:exact}a{color:inherit;text-decoration:none}h2,h3{break-after:avoid}}</style>',
  '</head><body>', banner,
  '<header><h1>', escape_html(professional_name), '</h1><p><strong>', escape_html(profile_name), '</strong></p>',
  if (nzchar(summary)) paste0('<p>', escape_html(summary), '</p>') else "",
  if (length(contact_items)) paste0('<p class="meta">', paste(contact_items, collapse = ' · '), '</p>') else "",
  '</header>',
  render_collection(sections$experience, tr("labels", "experience"), render_experience),
  render_collection(sections$education, tr("labels", "education"), render_education),
  render_collection(sections$publications, tr("labels", "publications"), render_publication),
  render_collection(sections$awards, tr("labels", "awards"), render_award),
  render_languages(language_records),
  if (length(skills)) paste0('<section><h2>', escape_html(tr("labels", "skills")), '</h2><ul>', paste0('<li>', escape_html(skills), '</li>', collapse = ""), '</ul></section>') else "",
  '<footer>', escape_html(profile$description[[lang]] %||% profile$description[["en"]] %||% ""),
  '<br>Generated ', format(Sys.Date(), "%Y-%m-%d"), ' · ', escape_html(profile_id), ' · ', lang, '</footer>',
  '</body></html>'
)

if (!dir.exists(out_dir)) dir.create(out_dir, recursive = TRUE)
base_name <- paste("cv", profile_id, lang, mode, sep = "-")
html_path <- file.path(out_dir, paste0(base_name, ".html"))
writeLines(html, html_path, useBytes = TRUE)
message("Wrote ", html_path)

if (identical(output_format, "all")) {
  if (!requireNamespace("pagedown", quietly = TRUE)) {
    stop("PDF requested but 'pagedown' is not installed. Install it with install.packages('pagedown').", call. = FALSE)
  }
  pdf_path <- file.path(out_dir, paste0(base_name, ".pdf"))
  pagedown::chrome_print(input = normalizePath(html_path), output = pdf_path, quiet = TRUE)
  message("Wrote ", pdf_path)
}
