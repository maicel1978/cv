# Comprobaciones mínimas de F2. Ejecutar desde la raíz del repositorio.

source("R/check_cv_data.R")
source("R/load_cv_data.R")

check_cv_data()

draft <- load_cv_data(mode = "draft")
stopifnot(inherits(draft, "cv_data"))
stopifnot(identical(draft$mode, "draft"))
stopifnot(length(draft$experience) == 6L)
stopifnot(length(draft$education) == 5L)
stopifnot(length(draft$skills) == 4L)
stopifnot(length(draft$languages) == 3L)
stopifnot(length(draft$awards) == 2L)
stopifnot(length(draft$publications) == 3L)
stopifnot(!is.null(draft$editorial))

final_error <- tryCatch(
  {
    load_cv_data(mode = "final")
    NULL
  },
  error = function(e) conditionMessage(e)
)
stopifnot(
  !is.null(final_error),
  grepl("nombre profesional aún no está confirmado", final_error, fixed = TRUE)
)

message("F2: carga y filtros básicos correctos. El render HTML/PDF aún debe verificarse.")
