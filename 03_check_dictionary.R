# 03_check_dictionary.R
# Reads real passages for the theme words, to check they mean CSR.
library(tidyverse)
library(quanteda)
library(quanteda.textstats)

corp <- readRDS("data/processed/corpus_core.rds")
toks_raw <- corp |> tokens(remove_punct = TRUE, remove_numbers = TRUE)

check_words <- function(pattern, n = 15, seed = 1) {
  set.seed(seed)
  kwic(toks_raw, pattern = pattern, window = 7) |>
    as_tibble() |>
    slice_sample(n = n) |>
    select(docname, pre, keyword, post)
}

# Environment words most likely to be noise
print(check_words(c("energy", "green", "waste")), n = Inf, width = Inf)

# Governance words most likely to be boilerplate
print(check_words(c("audit*", "compliance", "governance")), n = Inf, width = Inf)

# Which single words drive each theme
words_by_theme <- function(theme_words) {
  dfm(tokens_tolower(toks_raw)) |>
    dfm_select(theme_words, valuetype = "glob") |>
    textstat_frequency() |>
    as_tibble() |>
    select(feature, frequency) |>
    head(10)
}

dict_env <- c("environment*", "climate*", "carbon", "emission*", "renewable",
              "solar", "green", "biodiversity", "waste", "energy")
dict_gov <- c("governance", "ethic*", "compliance", "audit*", "transparen*",
              "corruption", "whistleblow*", "integrity")

print(words_by_theme(dict_env))
print(words_by_theme(dict_gov))