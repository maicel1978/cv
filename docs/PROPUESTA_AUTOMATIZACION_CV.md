# Propuesta de automatización curricular

**Estado:** propuesta arquitectónica; no modifica todavía los CV existentes ni publica documentos nuevos.  
**Repositorio:** `maicel1978/cv`  
**Rama:** `proposal/cv-automation`  
**Objetivo:** mantener una única fuente curricular reutilizable y generar documentos adaptados a distintas instituciones y formatos con el mínimo trabajo manual.

## 1. Decisión arquitectónica

Separar el sistema en cuatro capas:

1. **Datos maestros:** información curricular estructurada, versionada y con trazabilidad.
2. **Perfiles editoriales:** reglas para seleccionar y ordenar la información según el propósito del CV.
3. **Plantillas y motores de salida:** documentos institucionales, CV académicos e internacionales.
4. **Publicación y distribución:** generación local desde RStudio y publicación automática solo de versiones expresamente aprobadas como públicas.

La regla central es que los datos se mantienen una sola vez. Las plantillas no contienen copias independientes de la trayectoria.

## 2. Estructura propuesta

```text
cv/
├── data/
│   ├── master.yml                 # Datos curriculares canónicos
│   ├── publications.yml           # Publicaciones estructuradas
│   ├── education.yml              # Formación y títulos
│   ├── experience.yml             # Experiencia profesional
│   ├── awards.yml                 # Premios y reconocimientos
│   └── data_dictionary.yml        # Campos, estados y reglas
├── profiles/
│   ├── academic.yml               # Perfil académico/docente
│   ├── clinical_trials.yml        # Ensayos clínicos y regulación
│   ├── nutrition_public_health.yml# Encuestas, nutrición y fortificación
│   └── international.yml          # Perfil internacional general
├── templates/
│   ├── pagedown/                  # Reutilizar el CV HTML actual
│   ├── cencec/                    # Anexo 5 y otros formularios institucionales
│   ├── academic/
│   └── international/
├── R/
│   ├── read_cv_data.R
│   ├── validate_cv_data.R
│   ├── select_profile.R
│   ├── render_html.R
│   ├── render_docx.R
│   └── render_pdf.R
├── scripts/
│   ├── build_all.R
│   ├── build_one.R
│   └── check_data.R
├── output/                        # Salidas locales; no versionar documentos privados
├── public/                        # Solo CV públicos aprobados
├── docs/
│   ├── PROPUESTA_AUTOMATIZACION_CV.md
│   └── GUIA_DE_USO.md
├── .github/workflows/
│   └── build-public-cv.yml
├── renv.lock
└── README.md
```

Esta es una estructura objetivo, no una instrucción para crear todos los archivos de una vez. Se adaptará a la estructura real y se migrará por etapas.

## 3. Fuente maestra y trazabilidad

Cada dato debe almacenarse una sola vez y, cuando sea posible, acompañado de:

- identificador estable;
- valor y unidad o periodo, cuando corresponda;
- fuente documental o URL;
- estado: `confirmado`, `pendiente`, `por verificar` o `no publicable`;
- fecha de última verificación;
- alcance de uso: público, privado o restringido;
- notas de discrepancia, sin resolverlas automáticamente.

Ejemplo conceptual:

```yaml
identity:
  full_name:
    value: "Maicel Eugenio Monzón Pérez"
    status: confirmed
    visibility: public
  date_of_birth:
    value: null
    status: pending
    visibility: private
end{yaml}
```

El ejemplo no constituye una carga completa de datos. Los datos personales se incorporarán solo desde fuentes confirmadas y no se publicarán por defecto.

No se debe inferir una fecha, cargo, título, autoría, tutoría, idioma o reconocimiento para completar un formulario. Los campos faltantes deben generar una alerta clara.

## 4. Perfiles: seleccionar, no duplicar

Un perfil no será otra biografía independiente. Será una configuración que selecciona, prioriza y limita los registros de la fuente maestra.

Perfiles iniciales propuestos:

| Perfil | Prioridad |
|---|---|
| Académico/docente | Docencia, formación, investigación, publicaciones y tutorías verificadas |
| Ensayos clínicos/regulación | CENCEC, CECMED, metodología, evaluación de protocolos y resultados |
| Nutrición/salud pública | Encuestas, análisis de consumo aparente, fortificación y cooperación internacional |
| Internacional general | Experiencia, logros y competencias relevantes para convocatorias internacionales |

La selección de publicaciones y experiencia debe ser configurable. No se debe asumir que las tres publicaciones más recientes son siempre las más pertinentes para cada convocatoria.

## 5. Generación de documentos

### Salidas previstas

- HTML: CV navegable y versión pública.
- PDF: versión cerrada para enviar.
- DOCX: documentos editables y formularios institucionales.
- Plantillas recibidas: adaptación mediante un mapeo explícito de campos.

### Tecnologías

- **R y RStudio:** interfaz principal de trabajo.
- **YAML:** datos estructurados legibles y fáciles de editar.
- **Quarto/R Markdown:** documentos HTML y PDF.
- **pagedown:** conservar el diseño actual del CV internacional.
- **officer** (y, si procede, `flextable`): generación y edición controlada de DOCX.
- **renv:** reproducibilidad de dependencias.

No conviene forzar todas las salidas a través de una sola tecnología: pagedown es adecuado para el CV visual actual; officer es más apropiado para rellenar documentos Word institucionales.

## 6. Incorporación de una nueva plantilla con IA asistida

Flujo previsto cuando alguien envíe un formulario nuevo:

1. Se guarda una copia de la plantilla original en una carpeta de trabajo privada.
2. Se extraen los campos y se detectan tablas, casillas, instrucciones y restricciones de formato.
3. Un asistente de IA propone el mapeo entre los campos de la plantilla y los datos maestros.
4. El sistema marca los campos no cubiertos, ambiguos o que requieren una respuesta específica.
5. El usuario revisa y aprueba el mapeo.
6. R genera un borrador DOCX/PDF.
7. Se realiza una comprobación visual y de contenido antes de enviar.

### Papel de la IA

La IA será auxiliar para interpretar plantillas, proponer equivalencias y redactar versiones adaptadas. No será la fuente de verdad ni completará datos biográficos por inferencia.

La generación básica debe funcionar sin conexión a una API de IA. Así no se bloquea el sistema por límites, cambios de proveedor o falta de conexión.

Una API gratuita podría evaluarse como complemento opcional, pero no se debe prometer disponibilidad gratuita permanente. Tampoco se enviarán documentos con datos personales a servicios externos sin revisar sus condiciones y decidir expresamente qué información puede compartirse. La alternativa segura es anonimizar la plantilla o procesarla localmente.

## 7. Automatización y publicación web

### Flujo local

Desde RStudio, el usuario podrá ejecutar funciones como:

```r
source("R/load_all.R")

check_cv_data()
build_cv(profile = "academic", format = "pdf")
build_cv(profile = "clinical_trials", format = "docx")
build_all_public()
```

Los nombres anteriores son una interfaz propuesta, no funciones que ya existan.

### Flujo automático

GitHub Actions podrá:

1. instalar las dependencias fijadas;
2. validar los datos y los perfiles;
3. generar los CV públicos;
4. ejecutar controles de salida;
5. publicar únicamente los artefactos autorizados.

La publicación en `bioestadisticaedu.com` debe integrarse con el repositorio que realmente construye ese sitio. No se debe publicar automáticamente desde este repositorio hasta verificar el mecanismo actual de despliegue y configurar credenciales con permisos mínimos.

### Separación público/privado

- El repositorio público contendrá solo datos aprobados para difusión.
- Los currículos con fecha de nacimiento, teléfonos, direcciones, identificadores u otros datos privados se generarán localmente.
- Los archivos privados y temporales no se subirán a GitHub Actions ni al sitio web.
- El sitio ofrecerá enlaces a CV públicos seleccionados, no a todos los documentos producidos.

## 8. Validaciones obligatorias

Antes de generar un documento:

- campos obligatorios completos;
- estados de verificación aceptables para el uso previsto;
- fechas coherentes y orden cronológico correcto;
- títulos, instituciones y categorías sin contradicciones no resueltas;
- publicaciones con título, autoría, revista/editorial, año y DOI/URL cuando existan;
- tutorías y reconocimientos solo si están documentados;
- revisión de datos personales según visibilidad;
- control de que el PDF no tenga páginas en blanco, tablas cortadas o texto desbordado.

La validación debe distinguir entre error bloqueante y advertencia. Un dato pendiente no debe ocultarse ni transformarse en una afirmación.

## 9. Fases de implementación

### F0. Auditoría y preservación
- Inventariar todos los archivos y versiones actuales.
- Identificar datos duplicados, discrepancias y afirmaciones no verificadas.
- Mantener intacto el CV actual mientras se desarrolla el sistema.

### F1. Datos maestros mínimos
- Crear esquema YAML y diccionario de datos.
- Cargar identidad profesional, formación, experiencia, categorías, publicaciones y reconocimientos.
- Añadir fuente, estado y visibilidad a cada registro.
- Validar los datos sin generar todavía documentos oficiales.

### F2. Primer generador funcional
- Migrar el CV internacional actual para que consuma los datos maestros.
- Mantener su apariencia y comparar el resultado con la versión vigente.
- Crear los perfiles académico y ensayos clínicos/regulación.
- Generar HTML y PDF reproducibles.

### F3. Plantillas DOCX institucionales
- Incorporar el Anexo 5 del CENCEC como primera plantilla de prueba.
- Crear mapeo de campos y generación DOCX.
- Comparar el resultado con el formato original y revisar manualmente el PDF.
- Generalizar el mecanismo para futuras plantillas.

### F4. Interfaz de uso en RStudio
- Funciones simples para validar, elegir perfil, cargar plantilla y generar archivos.
- Registro de los documentos producidos y de la versión de datos utilizada.
- Guía paso a paso para uso cotidiano.

### F5. Publicación web
- Verificar repositorio y despliegue de bioestadisticaedu.com.
- Publicar solo variantes aprobadas.
- Añadir una página o sección de descarga con fecha de actualización.
- Automatizar la reconstrucción cuando cambien los datos públicos.

### F6. IA asistida opcional
- Probar extracción y mapeo de campos de plantillas.
- Comparar un proveedor gratuito con una alternativa local.
- Medir errores y tiempo ahorrado antes de integrar.
- Exigir aprobación humana antes de aceptar cambios en los datos maestros o enviar documentos.

## 10. Criterios de aceptación

La primera versión útil estará lista cuando:

1. Un cambio de un dato maestro se refleje en las variantes que lo utilizan, sin editar cada plantilla.
2. Se pueda generar desde RStudio al menos un CV HTML/PDF y un DOCX institucional.
3. El Anexo 5 del CENCEC pueda rellenarse sin alterar su estructura esencial.
4. Los campos desconocidos o no verificados se detecten y no se inventen.
5. Una salida pública no contenga datos marcados como privados.
6. La generación sea reproducible desde una instalación documentada.
7. La publicación web sea explícita, revisable y reversible.

## 11. Riesgos y decisiones que se posponen

- **API gratuita de IA:** se pospone la elección hasta tener el flujo determinista y evaluar privacidad, límites y estabilidad.
- **Interfaz web para subir plantillas:** se pospone; primero debe funcionar el flujo local desde RStudio.
- **Edición automática de datos maestros por IA:** descartada como comportamiento autónomo; cualquier propuesta requiere aprobación.
- **Publicación de documentos privados:** descartada.
- **Reescritura total del CV actual:** no necesaria; se migrará gradualmente y se compararán resultados.

## 12. Próximo paso recomendado

Completar F0 y F1: auditar el contenido actual de `cv_wfp_en.Rmd`, contrastarlo con las fuentes profesionales ya utilizadas, resolver los pendientes del README y crear una primera base maestra mínima con procedencia, estado y visibilidad. No iniciar aún la integración de IA ni la publicación web.

---

**Principio rector:** los datos se mantienen una vez; los perfiles deciden qué mostrar; las plantillas deciden cómo presentarlo; la IA ayuda a interpretar, pero nunca inventa ni aprueba información curricular.
