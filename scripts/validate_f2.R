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

final <- suppressWarnings(load_cv_data(mode = "final"))
stopifnot(inherits(final, "cv_data"))
stopifnot(identical(final$mode, "final"))
stopifnot(length(final$experience) == 0L)
stopifnot(length(final$education) == 0L)

message("F2: carga y filtros básicos correctos. El render HTML/PDF aún debe verificarse.")
