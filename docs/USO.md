# Guía breve de mantenimiento

## Añadir o corregir información

1. Edita el archivo correspondiente de `data/` en RStudio.
2. Conserva un `id` estable y registra una fuente concreta. Para experiencia usa `data/experience.yml`; para formación, `data/education.yml`; para bibliografía, `data/publications.yml`.
3. Para contenido que deba mostrarse en ambos idiomas, agrega `en` y `es` bajo `highlights` (experiencia) u otra propiedad localizada. Para nombres/cargos traducidos, edita `data/translations.yml`. Los títulos publicados se mantienen tal como aparecen en la publicación.
4. Revisa las selecciones y resúmenes en `profiles/*.yml`.
5. Ejecuta `source("R/check_cv_data.R"); check_cv_data()` y genera un borrador antes de marcar datos como confirmados.
6. Solo después de comprobar el dato con su fuente, cambia `status` a `confirmado`. Genera `--mode confirmed` para una versión de envío.

## Actualizar desde las fuentes externas

Las fuentes indicadas por el usuario son:

- Experiencia profesional: <https://bioestadisticaedu.com/experience/>
- Publicaciones: perfil de Google Scholar indicado en el CV.

Estas páginas son **referencias para revisión bajo demanda**, no sincronizaciones automáticas. Abre la fuente, compara el contenido con los registros del repositorio, actualiza el YAML y conserva la fecha o referencia revisada en `source`/`notes` cuando sea útil. Para Google Scholar, exportar referencias en BibTeX y verificar cada importación antes de añadirla es más fiable que extraer directamente la página: la interfaz puede cambiar y puede haber duplicados o metadatos erróneos.

No se implementa web scraping, scraping programado, API de pago ni publicación automática. GitHub Actions valida cambios y, cuando se ejecuta manualmente, genera artefactos descargables que caducan a los 14 días.

## Modos y privacidad

- `draft`: incluye registros públicos no marcados como `no_publicable` y muestra una advertencia destacada. Úsalo para revisión, no para postular.
- `confirmed`: solo incluye registros con `status: confirmado`. La veracidad no la certifica el programa: requiere revisión humana.
- Solo `visibility: public` se considera para el documento. No guardes secretos ni datos personales sensibles en un repositorio público; una etiqueta YAML no vuelve privado un archivo.

Los perfiles actuales son plantillas iniciales. Antes de enviar un documento, confirma las traducciones, cargos, fechas, logros, bibliografía y extensión final.
