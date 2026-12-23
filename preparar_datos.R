# Prepara datos/partidos_al.csv a partir de V-Party v2 (V-Dem)
# Correr desde la carpeta del proyecto
dir.create("datos", showWarnings = FALSE)
download.file(
  "https://raw.githubusercontent.com/vdeminstitute/vdemdata/master/data/vparty.RData",
  destfile = "datos/vparty.RData",
  mode = "wb"
)
load("datos/vparty.RData")
library(dplyr)
paises <- c("Argentina", "Bolivia", "Brazil", "Chile", "Colombia", "Costa Rica",
            "Dominican Republic", "Ecuador", "El Salvador", "Guatemala", "Honduras",
            "Mexico", "Nicaragua", "Panama", "Paraguay", "Peru", "Uruguay", "Venezuela")
partidos <- vparty |>
  filter(country_name %in% paises, year >= 1970, !is.na(v2pasoctie_osp)) |>
  select(country_name, year, v2pashname, v2paenname, v2pavote,
         starts_with(c("v2pasoctie_osp", "v2palocoff_osp", "v2paactcom_osp",
                       "v2panom_osp", "v2padisa_osp", "v2paind_osp")),
         v2pariglef_osp)
write.csv(partidos, "datos/partidos_al.csv", row.names = FALSE)

