# 01_build_corpus.R
# Builds a text corpus from Nigerian bank sustainability reports.
# Run from the project root (the folder containing this script).
# install.packages(c("tidyverse", "pdftools", "quanteda"))

library(tidyverse)
library(pdftools)
library(quanteda)

# Settings: which reports to use ----------------------------------------------
banks <- c("access", "firstbank", "stanbic", "uba")
years <- 2023:2024

dir.create("data/processed", recursive = TRUE, showWarnings = FALSE)

# 1. Find the PDFs to use ------------------------------------------------------
meta <- tibble(path = list.files("data/raw_pdfs", pattern = "\\.pdf$", full.names = TRUE)) |>
  mutate(
    file_name = basename(path),
    bank      = str_extract(file_name, "^[a-z]+"),
    year      = as.integer(str_extract(file_name, "(?<=_)\\d{4}"))
  ) |>
  filter(bank %in% banks, year %in% years) |>
  arrange(bank, year)

stopifnot(nrow(meta) > 0)
message("Reading ", nrow(meta), " reports...")

# 2. Extract text --------------------------------------------------------------
meta <- meta |>
  mutate(
    n_pages = map_int(path, \(f) pdf_info(f)$pages),
    text    = map_chr(path, \(f) paste(pdf_text(f), collapse = "\n"))
  )

# 3. Build the corpus ----------------------------------------------------------
corp <- corpus(
  meta$text,
  docnames = tools::file_path_sans_ext(meta$file_name),
  docvars  = meta |> select(bank, year, n_pages)
)

saveRDS(corp, "data/processed/corpus_core.rds")

# 4. Check the result ----------------------------------------------------------
summary(corp, n = ndoc(corp)) |>
  as_tibble() |>
  select(Text, Tokens, n_pages, bank, year) |>
  print(n = Inf)