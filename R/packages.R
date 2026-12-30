## packages ----

# define target packages
required_packages <- c(
  'tidycensus',
  'tidyverse',
  'kableExtra',
  'sf',
  'leaflet',
  'htmlwidgets',
  'plotly',
  "ggplot2",
  "packcircles",
  "patchwork",
  "dplyr",
  "purrr",
  'rnaturalearth',
  'rnaturalearthdata',
  'grid',
  'ggforce',
  'jsonlite',
  'giscoR',
  'rgbif', 
  'h3jsr', 
  'ggspatial', 
  'ggtext',
  'readr',
  'Guerry',
  'ggpattern',
  'slider',
  'svglite',
  'shadowtext',
  'ipumsr',
  'treemapify'
  )

# these packages are utilized in this project and must be installed ----
if (any(! required_packages %in% rownames(installed.packages()))) {
  # missing packages
  missing_packages <- required_packages[
    ! required_packages %in% rownames(installed.packages())
  ]

  # only install those needed
  lapply(missing_packages, pak::pak)

  # print a message to the console reporting that work is done
  print_message <- paste(
    "The following missing packages were attached via `pak::pak()`: ",
    paste(missing_packages, collapse = ", ")
  )
} else {
  # otherwise print a message to the console stating all is well
  message("All required packages are attached.")
}