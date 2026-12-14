# Revisión de la primera entrega (F0–F1)

Esta rama contiene una primera estructura de datos curriculares y una validación
estructural mínima. Está pensada para revisión humana; no es todavía un generador
de CV ni una versión lista para fusionar.

## Qué revisar

1. **Identidad y contacto:** `data/master.yml`.
2. **Experiencia:** `data/experience.yml`; comprobar cargo, institución, fechas y descripción.
3. **Formación:** `data/education.yml`; comprobar denominaciones oficiales y años.
4. **Publicaciones y premios:** `data/publications.yml` y `data/awards.yml`; completar o corregir los datos bibliográficos.
5. **Perfil internacional:** `profiles/international.yml`; es una selección inicial, no una decisión definitiva.
6. **Reglas:** `data/data_dictionary.yml`.

## Convenciones

- `por_verificar`: procede del CV anterior, pero no se ha contrastado.
- `pendiente`: falta el dato o la decisión.
- `confirmado`: solo después de revisar una fuente documental adecuada.
- `visibility: public` no significa que el dato esté confirmado.
- No se incluyó fecha de nacimiento, teléfono ni identificadores privados.
- El ORCID se dejó vacío deliberadamente hasta verificarlo.

## Cómo ejecutar la comprobación

Desde la raíz del repositorio en RStudio:

```r
install.packages("yaml") # solo si no está instalado
source("R/check_cv_data.R")
check_cv_data()
```

La comprobación revisa estructura, identificadores, estados y visibilidad. No
comprueba la veracidad de la información ni genera un documento.

## Criterio para aceptar esta entrega

Antes de fusionar, revisar los datos y corregir las discrepancias evidentes.
No es necesario completar ahora toda la bibliografía: puede permanecer pendiente,
pero debe quedar explícitamente identificada. No activar todavía publicación,
GitHub Actions, IA ni generación de DOCX/PDF.

## Archivos de esta entrega

- `data/`: datos candidatos y diccionario.
- `profiles/`: selección inicial para un perfil.
- `R/check_cv_data.R`: validación estructural.
- `docs/`: guía de revisión.
