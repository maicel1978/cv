# Revisión de datos curriculares

Los datos YAML son candidatos derivados de una versión anterior del CV y no han sido verificados de forma independiente. El generador y la automatización ya existen, pero esto **no** convierte los datos en hechos confirmados.

## Revisar antes de enviar una candidatura

1. Identidad, nombre preferido y contacto: `data/master.yml`.
2. Cargos, organizaciones, fechas y logros: `data/experience.yml`; contrastar con <https://bioestadisticaedu.com/experience/>.
3. Formación y tesis: `data/education.yml`.
4. Referencias bibliográficas completas y DOI: `data/publications.yml`; contrastar con fuentes editoriales y el perfil de Google Scholar.
5. Premios y nombres institucionales: `data/awards.yml`.
6. Traducciones y selección por escenario: `data/translations.yml` y `profiles/*.yml`.

## Estados

- `por_verificar`: candidato importado de un CV anterior u otra fuente no contrastada.
- `documentado_no_verificado`: existe un documento de respaldo, falta comprobarlo.
- `confirmado`: revisado por el usuario frente a una fuente adecuada.
- `pendiente`: falta dato o decisión; no se incluye en los borradores.
- `no_publicable`: no se debe mostrar en salidas.

`visibility: public` no equivale a confirmación factual. No guardes datos privados en un repositorio público: la etiqueta del YAML no protege el archivo.

## Validar y generar

```r
install.packages(c("yaml", "pagedown"))
source("R/check_cv_data.R"); check_cv_data()
```

En Terminal de RStudio:

```sh
Rscript R/build_cv.R --profile international --lang es --mode draft --format html
```

`draft` genera un documento marcado para revisión. `confirmed` solo funciona al confirmar el nombre y tener registros confirmados para el perfil. En GitHub Actions se puede ejecutar manualmente para descargar HTML y PDF; no hay publicación automática ni sincronización directa de las páginas externas.
