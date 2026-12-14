# Carga y selección de datos curriculares desde YAML.
# La selección nunca convierte un registro en verificado.

load_cv_data <- function(
  data_dir = "data",
  profile_file = "profiles/international.yml",
  mode = c("draft", "final")
) {
  mode <- match.arg(mode)

  if (!requireNamespace("yaml", quietly = TRUE)) {
    stop("Instale el paquete 'yaml' para cargar los datos curriculares.", call. = FALSE)
  }

  required_files <- c(
    "master.yml", "experience.yml", "education.yml",
    "publications.yml", "awards.yml", "skills.yml"
  )
  missing <- file.path(data_dir, required_files)
  missing <- missing[!file.exists(missing)]
  if (length(missing)) {
    stop("Faltan archivos de datos: ", paste(missing, collapse = ", "), call. = FALSE)
  }
  if (!file.exists(profile_file)) {
    stop("No existe el perfil: ", profile_file, call. = FALSE)
  }

  read_yaml <- function(path) yaml::read_yaml(path)
  master <- read_yaml(file.path(data_dir, "master.yml"))
  experience <- read_yaml(file.path(data_dir, "experience.yml"))$experience
  education <- read_yaml(file.path(data_dir, "education.yml"))$education
  publications <- read_yaml(file.path(data_dir, "publications.yml"))$publications
  awards <- read_yaml(file.path(data_dir, "awards.yml"))$awards
  skills_doc <- read_yaml(file.path(data_dir, "skills.yml"))
  profile <- read_yaml(profile_file)$profile

  if (is.null(profile$id) || is.null(profile$include)) {
    stop("El perfil debe declarar 'id' e 'include'.", call. = FALSE)
  }

  allowed_status <- if (mode == "final") {
    "confirmado"
  } else {
    c("confirmado", "documentado_no_verificado", "por_verificar")
  }

  is_eligible <- function(record) {
    !is.null(record$status) &&
      record$status %in% allowed_status &&
      !is.null(record$visibility) &&
      identical(record$visibility, "public")
  }

  select_records <- function(records, ids, collection) {
    if (is.null(ids)) return(list())
    if (!is.list(records)) {
      stop("La colección '", collection, "' no es una lista.", call. = FALSE)
    }
    ids <- unlist(ids, use.names = FALSE)
    available_ids <- vapply(records, function(x) {
      if (is.null(x$id)) NA_character_ else as.character(x$id)
    }, character(1))
    unknown <- setdiff(ids, available_ids)
    if (length(unknown)) {
      stop(
        "El perfil referencia IDs inexistentes en ", collection, ": ",
        paste(unknown, collapse = ", "),
        call. = FALSE
      )
    }
    selected <- records[match(ids, available_ids)]
    selected[vapply(selected, is_eligible, logical(1))]
  }

  include <- profile$include
  selected <- list(
    experience = select_records(experience, include$experience, "experience"),
    education = select_records(education, include$education, "education"),
    publications = select_records(publications, include$publications, "publications"),
    awards = select_records(awards, include$awards, "awards")
  )

  identity <- master$identity
  identity <- identity[vapply(identity, function(entry) {
    !is.null(entry$status) &&
      entry$status %in% allowed_status &&
      !is.null(entry$visibility) &&
      identical(entry$visibility, "public") &&
      !is.null(entry$value)
  }, logical(1))]

  eligible_aux <- function(x) {
    if (is.null(x) || !length(x)) return(list())
    x[vapply(x, is_eligible, logical(1))]
  }

  editorial <- profile$editorial
  if (!is.null(editorial) && !is_eligible(editorial)) editorial <- NULL

  if (mode == "final" &&
      !any(c("professional_name", "full_name") %in% names(identity))) {
    stop(
      "No se puede generar un CV final: el nombre profesional aún no está confirmado.",
      call. = FALSE
    )
  }

  structure(
    list(
      profile = profile,
      editorial = editorial,
      mode = mode,
      identity = identity,
      experience = selected$experience,
      education = selected$education,
      publications = selected$publications,
      awards = selected$awards,
      skills = eligible_aux(skills_doc$skills),
      languages = eligible_aux(skills_doc$languages)
    ),
    class = "cv_data"
  )
}
