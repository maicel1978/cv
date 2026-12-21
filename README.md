# CV de Maicel E. Monzón-Pérez

CV mantenido en datos YAML y generado con R. El mismo registro alimenta perfiles en español e inglés, en HTML y PDF.

## Uso en RStudio

1. Abre `cv.Rproj` en RStudio.
2. Instala una vez las dependencias:

   ```r
   install.packages(c("yaml", "pagedown"))
   ```

3. En RStudio, abre **Tools → Terminal** y ejecuta el comando que necesites (sustituye perfil o idioma según corresponda):

   ```sh
   Rscript R/build_cv.R --profile international --lang es --mode draft --format html
   Rscript R/build_cv.R --profile nutrition --lang en --mode draft --format all
   ```

   `--format html` genera HTML; `--format all` genera HTML y PDF (requiere Chrome/Chromium para `pagedown`). Los resultados quedan en `build/`, que no se sube a Git.

## Descargar desde GitHub

Una vez que este workflow esté integrado en la rama predeterminada, ve a **Actions → CV validation and downloads → Run workflow**; selecciona perfil, idioma y modo. Al finalizar, descarga el artefacto de la ejecución; contiene los PDF y HTML y se conserva 14 días. El flujo no publica el CV en una web ni modifica los datos.

Perfiles iniciales: `international`, `nutrition` y `clinical-trials`. Son selecciones editables, no decisiones definitivas.

## Datos y verificación

- `data/`: registro principal; `data/translations.yml`: etiquetas y traducciones para presentación.
- `profiles/`: selección por propósito y resumen bilingüe.
- `R/check_cv_data.R`: validación de estructura y referencias de perfiles.
- `R/build_cv.R`: generador de CV.
- `docs/USO.md`: flujo de actualización y límites de sincronización.
- `cv_wfp_en.Rmd`: plantilla anterior conservada como archivo; no editar ni usar para generar el CV vigente.

Los registros existentes proceden del CV anterior y **no están verificados**. `draft` los incluye, con aviso visible; úsalo solo para revisar. `confirmed` incluye únicamente elementos cuyo estado sea `confirmado`. No cambies ese estado hasta comprobar la información y su fuente. Los borradores no son versiones listas para enviar.
