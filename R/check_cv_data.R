# Validación estructural inicial de los YAML curriculares.
# Requiere el paquete yaml. No valida la veracidad biográfica ni sustituye
# la revisión humana de fuentes.
check_cv_data <- function(data_dir = "data") {
  if (!requireNamespace("yaml", quietly = TRUE)) {
    stop("Instale el paquete 'yaml' para validar los datos.", call. = FALSE)
  }

  files <- c(
    "master.yml", "experience.yml", "education.yml",
    "publications.yml", "awards.yml", "data_dictionary.yml"
  )
  paths <- file.path(data_dir, files)
  missing <- paths[!file.exists(paths)]
  if (length(missing)) {
    stop("Faltan archivos: ", paste(missing, collapse = ", "), call. = FALSE)
  }

  docs <- lapply(paths, yaml::read_yaml)
  names(docs) <- files

  allowed_status <- c(
    "confirmado", "documentado_no_verificado",
    "por_verificar", "pendiente", "no_publicable"
  )
  allowed_visibility <- c("public", "private", "restricted")

  collections <- list(
    experience = docs[["experience.yml"]]$experience,
    education = docs[["education.yml"]]$education,
    publications = docs[["publications.yml"]]$publications,
    awards = docs[["awards.yml"]]$awards
  )

  errors <- character()
  for (collection_name in names(collections)) {
    records <- collections[[collection_name]]
    if (is.null(records)) next
    ids <- vapply(records, function(x) as.character(x$id %||% NA_character_), character(1))
    if (anyNA(ids) || any(!nzchar(ids))) {
      errors <- c(errors, paste(collection_name, "contiene registros sin id"))
    }
    if (anyDuplicated(ids)) {
      errors <- c(errors, paste(collection_name, "contiene id duplicados"))
    }
    for (i in seq_along(records)) {
      record <- records[[i]]
      if (is.null(record$status) || !record$status %in% allowed_status) {
        errors <- c(errors, paste(collection_name, ids[i], "tiene status inválido"))
      }
      if (is.null(record$visibility) || !record$visibility %in% allowed_visibility) {
        errors <- c(errors, paste(collection_name, ids[i], "tiene visibility inválida"))
      }
      if (is.null(record$source) || !nzchar(record$source)) {
        errors <- c(errors, paste(collection_name, ids[i], "no declara source"))
      }
    }
  }

  if (length(errors)) {
    stop(paste(errors, collapse = "\n"), call. = FALSE)
  }

  message("Estructura YAML válida. Esto no certifica la exactitud de los datos.")
  invisible(TRUE)
}

# Operador auxiliar local para evitar depender de paquetes adicionales.
`%||%` <- function(x, y) if (is.null(x)) y else x
