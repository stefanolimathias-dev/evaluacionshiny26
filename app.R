# Vínculos de los partidos políticos con las organizaciones sociales en América Latina
# Datos: V-Party v2 (V-Dem Institute, 2022).

library(shiny)     # estructura de la app
library(bslib)     # tema visual
library(ggplot2)   # gráficos
library(plotly)    # gráficos interactivos (zoom y datos al pasar el mouse)
library(dplyr)     # filtrar y agrupar los datos

################################################################################

## AJUSTES GENERALES. Acá se cambia el aspecto de la app sin tocar el resto.
TITULO <- "Vínculos de los partidos políticos con las organizaciones en AL"

# COLORES
COLOR_PRINCIPAL  <- "#E01E37"   # rojo, para botón, sliders y pestaña activa
COLOR_SECUNDARIO <- "#8A8A8A"   # gris, para elementos secundarios
COLOR_FONDO      <- "#0D0D0D"   # negro, fondo de la página y de los gráficos
COLOR_TEXTO      <- "#FFFFFF"   # blanco, color de las letras

# Tipografías de Google Fonts, una para el texto y otra para los títulos.
FUENTE_TEXTO   <- "Inter"
FUENTE_TITULOS <- "Oswald"

# Lado de la barra de filtros, "left" (izquierda) o "right" (derecha).
LADO_BARRA <- "left"

# Estilo de las pestañas, "pills" (botones) o "tabs" (solapas).
ESTILO_PESTANAS <- "pills"

# Alto de los gráficos, en píxeles.
ALTO_GRAFICO <- "500px"

# Cuándo se actualizan los resultados.
# TRUE  solo al apretar el botón "Aplicar filtros".
# FALSE apenas se mueve un filtro, sin botón.
USAR_BOTON <- TRUE

# Aspecto de los gráficos. Parte de theme_minimal() y pone fondo negro y letras blancas,
# para que no queden como un cuadro blanco sobre la página.
TEMA_GRAFICO <- theme_minimal(base_size = 14) +
  theme(plot.background  = element_rect(fill = COLOR_FONDO, colour = COLOR_FONDO),
        panel.background = element_rect(fill = COLOR_FONDO, colour = COLOR_FONDO),
        text       = element_text(colour = COLOR_TEXTO),
        axis.text  = element_text(colour = COLOR_TEXTO),
        strip.text = element_text(colour = COLOR_TEXTO),
        panel.grid = element_line(colour = "#333333"))

# Colores de las barras según la ideología del partido.
COLOR_IZQUIERDA <- "#D62828"
COLOR_DERECHA   <- "#4CC9F0"

# Formato de la tabla.
TABLA_RAYADA  <- TRUE     # filas alternadas con otro fondo
TABLA_BORDES  <- FALSE    # líneas alrededor de cada celda
TABLA_ESPACIO <- "s"      # separación entre filas, "xs", "s", "m" o "l"

# Fin de los ajustes generales
################################################################################


# bs_theme() junta los colores y las tipografías de arriba en el tema visual de la app.
tema_curso <- bs_theme(
  version = 5, bg = COLOR_FONDO, fg = COLOR_TEXTO,
  primary = COLOR_PRINCIPAL, secondary = COLOR_SECUNDARIO,
  base_font    = font_google(FUENTE_TEXTO,   local = FALSE),
  heading_font = font_google(FUENTE_TITULOS, local = FALSE)
)

################################################################################

# CÓDIGO ESTÁTICO. Se ejecuta una sola vez, al iniciar la app.

# Cada fila de la base es un partido en una elección.
# La ruta es relativa para que funcione en cualquier computadora y una vez publicada.
partidos <- read.csv("datos/partidos_al.csv", encoding = "UTF-8")

# Lista de países sin repetir y en orden alfabético, para el menú.
paises <- sort(unique(partidos$country_name))

# Muestra los números enteros completos en vez de notación científica.
options(scipen = 999)


################################################################################
# INTERFAZ (UI)

# Pieza A. La barra lateral con los filtros. El primer texto de cada input es su id,
# el nombre con el que el server lee lo que eligió la persona (input$id).
barra <- sidebarPanel(
  h4("Filtros"),

  # Dos puntas: guarda el año inicial y el final.
  sliderInput("periodo", "Período:",
              min = 1970, max = 2019,
              value = c(1970,2019),
              step = 1, sep = ""),
  
  # multiple = TRUE permite comparar varios países.
  selectInput("paises", "Países:",
              choices  = paises,
              selected = c("Uruguay", "Brazil"),
              multiple = TRUE),

  # Una punta: el vínculo mínimo que tiene que tener un partido para aparecer.
  sliderInput("vinculos", "Vínculo mínimo con organizaciones sociales (0 a 4):",
              min = 0, max = 4, value = 0, step = 0.1),

  textInput("titulo", "Título del gráfico:", value = "Vínculo con organizaciones sociales"),

  # Los filtros se aplican al apretar este botón (ver USAR_BOTON, arriba).
  if (USAR_BOTON) actionButton("aplicar", "Aplicar filtros", class = "btn-primary"),

  hr(),   # línea divisoria

  p("Fuente: V-Party v2, V-Dem Institute (2022). Selección propia: 18 países, 1970-2019.")
)


# Pieza B. El resumen de arriba: partidos, siglas y mayor votación.
numeros <- fluidRow(
  column(4, h5("Partidos"),          h5(textOutput("partidos"),     class = "text-primary")),
  column(4, h5("Siglas"),            h5(textOutput("siglas"),       class = "text-primary")),
  column(4, h5("El más votado"),     h5(textOutput("mas_votado"),   class = "text-primary"))
)

# Pieza C. Las pestañas con los resultados. Cada *Output() reserva el lugar que
# después llena el output del mismo nombre en el server.
pestanas <- tabsetPanel(
  type = ESTILO_PESTANAS,

  tabPanel("Gráfico",
           br(),
           plotOutput("grafico", height = ALTO_GRAFICO)),

  # plotlyOutput() es como plotOutput(), pero para un gráfico interactivo.
  tabPanel("Dispersión",
           br(),
           p("Todos los partidos y elecciones de los países elegidos. Pasá el mouse por un punto para ver el detalle.",
             "Arrastrá para hacer zoom y hacé doble clic para volver."),
           plotlyOutput("dispersion", height = ALTO_GRAFICO)),

  tabPanel("Tabla",
           br(),
           tableOutput("tabla")),

  tabPanel("Ayuda",
           br(),
           p("Esta app permite explorar qué tan vinculados están los partidos latinoamericanos con organizaciones sociales. El gráfico, la tabla y el resumen muestran a los dos partidos más votados de cada país en su última elección con datos dentro del período elegido."),
           p(strong("Vínculo:"), "va de 0 (sin lazos con organizaciones sociales) a 4 (el partido las controla). Mide intensidad; no distingue el tipo de organización."),
           p(strong("Ideología:"), "escala económica de 0 (izquierda) a 6 (derecha). Izquierda es menos de 3 y derecha, 3 o más."),
           p(strong("Votos:"), "porcentaje de votos de cada partido según V-Party."),
           p(strong("Datos:"), "V-Party v2, del V-Dem Institute (Universidad de Gotemburgo). Son evaluaciones de expertos, no conteos. Los nombres figuran en inglés."))
)

# La página completa: título, barra lateral y panel principal.
ui <- fluidPage(
  theme = tema_curso,

  # Detalles que bs_theme() no cubre: fondo de la barra, línea roja bajo el título
  # y letras blancas en el resumen y las pestañas.
  tags$style("
    .well { background-color: #1A1A1A; border: 1px solid #333333; }
    h2 { border-bottom: 4px solid #E01E37; padding-bottom: 8px; }
    .text-primary, .nav-link { color: white !important; }
    .shiny-output-error-validation { color: white; }
  "),

  titlePanel(TITULO),

  sidebarLayout(
    position = LADO_BARRA,
    barra,
    mainPanel(
      numeros,
      hr(),
      pestanas
    )
  )
)


################################################################################
# SERVIDOR (SERVER)


server <- function(input, output, session) {

  # 1) El filtro. Se escribe una sola vez y lo usan todos los resultados.
  # reactive() lo recalcula cuando cambia alguno de los inputs que lee.
  datos_filtrados <- reactive({
    validate(need(input$paises, "Elegí al menos un país."))

    d <- partidos[partidos$country_name %in% input$paises &    # países elegidos
                  partidos$year >= input$periodo[1] &          # desde el primer año
                  partidos$year <= input$periodo[2], ]         # hasta el último año

    # Marca qué partidos llegan al vínculo mínimo. No se descartan todavía, para que
    # "los más votados" no dependan de este filtro.
    d$cumple <- d$v2pasoctie_osp >= input$vinculos
    d
  })

  # 2) eventReactive() guarda el resultado del filtro y lo actualiza solo al apretar
  # el botón. ignoreNULL = FALSE hace que también calcule al abrir la app.
  datos_con_boton <- eventReactive(input$aplicar, {
    datos_filtrados()
  }, ignoreNULL = FALSE)

  # datosev es la versión que usan los resultados, con o sin botón.
  if (USAR_BOTON) {
    datosev <- datos_con_boton
  } else {
    datosev <- datos_filtrados
  }

  # 3) Los dos partidos más votados de cada país. Se calcula una vez y lo comparten
  # el gráfico, la tabla y el resumen.
  principales <- reactive({
    d <- datosev() |>
      filter(!is.na(v2pavote)) |>                       # saca los partidos sin dato de votos
      group_by(country_name, year) |>
      filter(n() >= 2) |>                               # elecciones con al menos dos partidos
      group_by(country_name) |>                         # ahora, por país
      filter(year == max(year)) |>                      # la última elección
      slice_max(v2pavote, n = 2, with_ties = FALSE) |>  # los dos más votados
      ungroup() |>
      filter(cumple)                                    # recién acá, el vínculo mínimo

    validate(need(nrow(d) > 0, "Ningún partido cumple con esos filtros."))
    d
  })

  # Resumen de arriba. paste() junta varios nombres en un solo texto.
  output$partidos <- renderText({
    paste(principales()$v2paenname, collapse = " | ")
  })

  output$siglas <- renderText({
    paste(principales()$v2pashname, collapse = " | ")
  })

  output$mas_votado <- renderText({
    d <- slice_max(principales(), v2pavote, n = 1, with_ties = FALSE)
    paste0(d$v2pashname, ": ", d$v2pavote, " %")
  })

  # Gráfico de barras, un cuadro por país. El largo de la barra es el vínculo y el
  # color, la ideología. reorder() ordena las barras de mayor a menor.
  output$grafico <- renderPlot({
    d <- principales()
    d$etiqueta <- paste0(d$v2paenname, " (", d$v2pashname, ")")   # nombre y sigla

    ggplot(d, aes(x = v2pasoctie_osp, y = reorder(etiqueta, v2pasoctie_osp))) +
      geom_col(aes(fill = v2pariglef_osp < 3)) +
      facet_wrap(~country_name, scales = "free_y") +
      scale_x_continuous(limits = c(0, 4)) +
      scale_y_discrete(labels = scales::label_wrap(20)) +         # parte los nombres largos
      scale_fill_manual(values = c("TRUE" = COLOR_IZQUIERDA, "FALSE" = COLOR_DERECHA),
                        labels = c("TRUE" = "Izquierda", "FALSE" = "Derecha"), name = NULL) +
      labs(title = input$titulo, x = "Vínculo con organizaciones sociales (0 a 4)", y = NULL) +
      TEMA_GRAFICO
  })

  # Dispersión con todos los partidos, un punto por elección. ggplotly() vuelve
  # interactivo el ggplot y tooltip = "text" define qué se ve al pasar el mouse.
  output$dispersion <- renderPlotly({
    d <- datosev()[datosev()$cumple, ]
    validate(need(nrow(d) > 0, "Ningún partido cumple con esos filtros."))

    g <- ggplot(d, aes(x = v2pasoctie_osp, y = v2paenname, colour = country_name,
                       text = paste0(v2pashname, " (", year, "): ",
                                     round(v2pasoctie_osp, 2)))) +
      geom_point(size = 3) +
      labs(x = "Vínculo con organizaciones sociales (0 a 4)", y = NULL, colour = "País") +
      TEMA_GRAFICO
    ggplotly(g, tooltip = "text")
  })

  # Tabla con los mismos partidos del gráfico. Primero se eligen las columnas y
  # después se les pone un nombre legible.
  output$tabla <- renderTable({
    d <- principales()
    d <- d[order(d$country_name, -d$v2pavote),
           c("year", "country_name", "v2pashname", "v2paenname", "v2pavote", "v2pasoctie_osp")]
    names(d) <- c("Año electoral", "País", "Sigla", "Partido", "Votos (%)", "Vínculo (0 a 4)")
    d[["Votos (%)"]] <- paste(d[["Votos (%)"]], "%")
    d
  },
  striped  = TABLA_RAYADA,
  bordered = TABLA_BORDES,
  spacing  = TABLA_ESPACIO
  )
}

################################################################################
# ARRANCAR LA APP
shinyApp(ui = ui, server = server)
