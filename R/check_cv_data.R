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
  errors <- character()

  collection_keys <- c(
    experience = "experience",
    education = "education",
    publications = "publications",
    awards = "awards"
  )
  collections <- lapply(names(collection_keys), function(file) {
    doc <- docs[[paste0(file, ".yml")]]
    key <- collection_keys[[file]]
    if (is.null(doc[[key]]) || !is.list(doc[[key]])) {
      errors <<- c(errors, paste0(file, ".yml debe contener una lista '", key, "'"))
      return(NULL)
    }
    doc[[key]]
  })
  names(collections) <- names(collection_keys)

  identity <- docs[["master.yml"]]$identity
  if (is.null(identity) || !is.list(identity) || !length(identity)) {
    errors <- c(errors, "master.yml debe contener una sección 'identity' no vacía")
  } else {
    for (field_name in names(identity)) {
      entry <- identity[[field_name]]
      if (is.null(entry) || !is.list(entry)) {
        errors <- c(errors, paste("identity", field_name, "debe ser una entrada estructurada"))
        next
      }
      if (is.null(entry$status) || length(entry$status) != 1L ||
          !entry$status %in% allowed_status) {
        errors <- c(errors, paste("identity", field_name, "tiene status inválido"))
      }
      if (is.null(entry$visibility) || length(entry$visibility) != 1L ||
          !entry$visibility %in% allowed_visibility) {
        errors <- c(errors, paste("identity", field_name, "tiene visibility inválida"))
      }
      if (!is.null(entry$value) &&
          (is.null(entry$source) || !nzchar(entry$source))) {
        errors <- c(errors, paste("identity", field_name, "no declara source"))
      }
    }
  }

  for (collection_name in names(collections)) {
    records <- collections[[collection_name]]
    if (is.null(records)) next
    if (!length(records)) {
      errors <- c(errors, paste(collection_name, "no contiene registros"))
      next
    }

    ids <- vapply(records, function(x) {
      if (is.null(x$id)) NA_character_ else as.character(x$id)
    }, character(1))

    if (anyNA(ids) || any(!nzchar(ids))) {
      errors <- c(errors, paste(collection_name, "contiene registros sin id"))
    }
    if (anyDuplicated(ids)) {
      errors <- c(errors, paste(collection_name, "contiene id duplicados"))
    }

    for (i in seq_along(records)) {
      record <- records[[i]]
      record_id <- if (is.na(ids[i])) paste0("#", i) else ids[i]

      if (is.null(record$status) || length(record$status) != 1L ||
          !record$status %in% allowed_status) {
        errors <- c(errors, paste(collection_name, record_id, "tiene status inválido"))
      }
      if (is.null(record$visibility) || length(record$visibility) != 1L ||
          !record$visibility %in% allowed_visibility) {
        errors <- c(errors, paste(collection_name, record_id, "tiene visibility inválida"))
      }
      if (is.null(record$source) || !nzchar(record$source)) {
        errors <- c(errors, paste(collection_name, record_id, "no declara source"))
      }
    }
  }

  if (length(errors)) {
    stop(paste(errors, collapse = "\n"), call. = FALSE)
  }

  message("Estructura YAML válida. Esto no certifica la exactitud de los datos.")
  invisible(TRUE)
}
