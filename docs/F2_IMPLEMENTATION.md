# F2 — generación del CV internacional desde YAML

## Objetivo

Generar una versión del CV internacional a partir de los datos estructurados, sin sustituir todavía el documento original `cv_wfp_en.Rmd`.

## Archivos añadidos

- `R/load_cv_data.R`: carga los archivos YAML, resuelve los IDs incluidos en el perfil y aplica filtros de estado y visibilidad.
- `data/skills.yml`: habilidades e idiomas trasladados desde el CV actual.
- `cv_wfp_en_yaml.Rmd`: primera plantilla dinámica basada en el perfil `international`.
- `scripts/validate_f2.R`: comprobaciones básicas de carga y selección.

Los textos trasladados desde el CV anterior conservan `status: por_verificar`. Su traslado no constituye una validación factual.

## Modos de salida

- `draft`: permite registros `confirmado`, `documentado_no_verificado` y `por_verificar`, siempre que su visibilidad sea `public`. La plantilla imprime una advertencia visible de borrador.
- `final`: incluye exclusivamente registros con `status: confirmado` y visibilidad `public`.

El modo `final` puede producir secciones vacías mientras no se verifiquen los datos. Es un comportamiento deliberado: no se debe convertir información no verificada en un CV final por conveniencia.

## Ejecución desde RStudio

Instalar, si hace falta:

```r
install.packages(c("yaml", "rmarkdown", "pagedown"))
```

Validar estructura y selección:

```r
source("scripts/validate_f2.R")
```

Generar borrador:

```r
rmarkdown::render(
  "cv_wfp_en_yaml.Rmd",
  output_file = "cv_wfp_en_draft.html",
  params = list(mode = "draft")
)
```

Generar versión final (solo registros confirmados):

```r
rmarkdown::render(
  "cv_wfp_en_yaml.Rmd",
  output_file = "cv_wfp_en_final.html",
  params = list(mode = "final")
)
```

Convertir a PDF después de revisar el HTML:

```r
pagedown::chrome_print("cv_wfp_en_draft.html")
```

## Limitaciones conocidas antes de aceptar F2

1. No se ha verificado todavía el render HTML/PDF ni la paginación en el entorno RStudio del usuario.
2. La plantilla dinámica debe compararse visualmente con `cv_wfp_en.Rmd`; no se presupone equivalencia de diseño.
3. El resumen profesional inicial continúa en el Rmd y deberá trasladarse a YAML en una iteración posterior para completar la separación entre datos y presentación.
4. Las publicaciones son solo una selección mínima del CV anterior, no el inventario bibliográfico completo.
5. No hay importación automática desde bioestadisticaedu.com en esta fase.
6. No se incorpora IA ni servicios externos.

## Criterio de aceptación

F2 no se considera terminado hasta que el usuario pueda ejecutar el script de validación y renderizar HTML/PDF desde RStudio, y se haya comparado el contenido y la presentación con el CV original. La rama no debe fusionarse antes de esa revisión.
