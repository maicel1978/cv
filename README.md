# CV · Maicel E. Monzón-Pérez

Repositorio para mantener datos curriculares estructurados y generar distintas versiones del CV.

## CV original

Se conserva la plantilla anterior como referencia:

```r
rmarkdown::render("cv_wfp_en.Rmd")
pagedown::chrome_print("cv_wfp_en.html")
```

## Generación desde datos YAML (F2 en desarrollo)

La nueva plantilla `cv_wfp_en_yaml.Rmd` consume los datos de `data/` y el perfil `profiles/international.yml`.

```r
source("scripts/validate_f2.R")

rmarkdown::render(
  "cv_wfp_en_yaml.Rmd",
  output_file = "cv_wfp_en_draft.html",
  params = list(mode = "draft")
)
```

El modo `draft` muestra una advertencia visible porque los registros importados todavía requieren verificación. El modo `final` solo incluye registros confirmados:

```r
rmarkdown::render(
  "cv_wfp_en_yaml.Rmd",
  output_file = "cv_wfp_en_final.html",
  params = list(mode = "final")
)
```

Ver `docs/F2_IMPLEMENTATION.md` para instrucciones, limitaciones y criterios de aceptación.

## Fuentes y responsabilidades

- `data/*.yml` es la fuente operativa que consume el generador.
- [bioestadisticaedu.com/experience](https://bioestadisticaedu.com/experience/) y [bioestadisticaedu.com/publication](https://bioestadisticaedu.com/publication/) son fuentes externas de referencia para contrastar y actualizar experiencia y publicaciones.
- En F2 no se hace scraping ni sincronización automática. La importación futura deberá ser explícita, revisable y no sobrescribir datos confirmados sin aprobación.
- Los datos públicos del sitio no se consideran automáticamente verificados: cada registro conserva su estado y procedencia.

## Perfiles previstos

| Perfil | Orientación | Estado |
|---|---|---|
| `international` | Nutrición, encuestas, fortificación y experiencia internacional | En desarrollo |
| `trials_regulation` | Ensayos clínicos, bioestadística y evaluación regulatoria | Futuro |

No se incorpora IA ni servicios externos al proceso de generación en F2. La adaptación asistida de contenido podrá evaluarse en una fase posterior, siempre con revisión humana.
