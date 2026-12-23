# Vínculos de los partidos políticos con las organizaciones sociales en América Latina

Trabajo final del curso de Educación Permanente "Visualización interactiva de datos con R y Shiny" (Facultad de Ciencias Sociales, Udelar, 2026).

**Autor:** Mathias Stefanoli

- **App publicada:** https://01a2a0b5-bba4-f66c-d07a-796bdb9d96c8.share.connect.posit.cloud/
- **Repositorio:** https://github.com/stefanolimathias-dev/evaluacionshiny26

## Qué hace la app

Permite explorar qué tan vinculados están los partidos latinoamericanos con organizaciones sociales. Se eligen países, período y un vínculo mínimo, y la app muestra a los dos partidos más votados de cada país en su última elección con datos dentro de ese período.

## Archivos

| Archivo | Contenido |
|---|---|
| `app.R` | La aplicación |
| `datos/partidos_al.csv` | Base que usa la app: 1.001 filas (partido y elección), 18 países, 1970-2019 |
| `preparar_datos.R` | Script que genera esa base a partir de la original |

## Cómo ejecutarla

1. Instalar los paquetes, una sola vez:

   ```r
   install.packages(c("shiny", "bslib", "ggplot2", "plotly", "dplyr", "scales"))
   ```

2. Abrir `app.R` en RStudio y apretar **Run App**.

No hace falta correr `preparar_datos.R`: la base ya está en `datos/`.

## Datos

- **Fuente:** V-Party v2, V-Dem Institute, Universidad de Gotemburgo (febrero de 2022). https://doi.org/10.23696/vpartydsv2
- **Descarga:** 18 de diciembre de 2026, desde el paquete `vdemdata` del V-Dem Institute (https://github.com/vdeminstitute/vdemdata), que se distribuye con licencia GPL-3.
- **Transformaciones:** se seleccionaron 18 países, las elecciones desde 1970 y 30 de las 384 columnas. No se modificó ningún valor.
- **Datos personales:** no contiene. La unidad de análisis es el partido y no se identifica a los expertos que hicieron las evaluaciones.

## Variables principales

| Variable | Significado |
|---|---|
| `country_name`, `year` | País y año de la elección |
| `v2paenname`, `v2pashname` | Nombre (en inglés) y sigla del partido |
| `v2pavote` | Porcentaje de votos |
| `v2pasoctie_osp` | Vínculo con organizaciones sociales, de 0 a 4 |
| `v2pariglef_osp` | Posición económica, de 0 (izquierda) a 6 (derecha) |
