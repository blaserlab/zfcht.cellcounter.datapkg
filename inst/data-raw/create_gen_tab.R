library(tidyverse)
gen_tab <- tribble(
  ~Input, ~Keyence_StarDist, ~Keyence_mcSAM, ~Keyence_CpSAM,
  ~Chem_StarDist, ~Chem_mcSAM, ~Chem_CpSAM,
  ~Combined_StarDist, ~Combined_mcSAM, ~Combined_CpSAM,

  "Full Img",  "50% / 15", "50% / 15", "50% / 15", "50% / 11", "33% / 10", "33% / 10", "50% / 11", "33% / 10", "33% / 10",
  "CHT",       "50% / 15", "50% / 15", "50% / 15", "50% / 11", "33% / 10", "33% / 10", "50% / 11", "33% / 10", "33% / 10",
  "CHT+Patch", "75% / 17", "8x / 24",  "8x / 24",  "75% / 17", "8x / 24",  "8x / 24",  "75% / 17", "8x / 24",  "8x / 24"
)
save(
  gen_tab,
  file = "~/xavier_workspace/zfcht.cellcounter.datapkg/data/gen_tab.rda"
)
