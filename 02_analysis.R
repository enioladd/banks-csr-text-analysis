# 02_analysis.R
# CSR themes in Nigerian bank sustainability reports (2023-2024)
library(tidyverse)
library(quanteda)

corp <- readRDS("data/processed/corpus_core.rds")
dir.create("output", showWarnings = FALSE)

# 1. Clean the text ------------------------------------------------------------
extra_stop <- c("bank", "banks", "report", "reports", "plc", "group", "holdings",
                "holdco", "access", "stanbic", "ibtc", "uba", "firstbank", "first",
                "also", "including", "across", "well", "new", "year", "years", "us",
                "per", "cent", "may", "within", "one", "two",
                "sustainability", "sustainable")

toks <- corp |>
  tokens(remove_punct = TRUE, remove_numbers = TRUE,
         remove_symbols = TRUE, remove_url = TRUE) |>
  tokens_tolower() |>
  tokens_remove(c(stopwords("en"), extra_stop)) |>
  tokens_select(min_nchar = 3)

dfmat <- dfm(toks)
meta  <- docvars(dfmat) |> mutate(doc_id = docnames(dfmat))

# 2. Most frequent words per bank ----------------------------------------------
top_words <- dfmat |>
  dfm_group(groups = docvars(dfmat, "bank")) |>
  convert(to = "data.frame") |>
  pivot_longer(-doc_id, names_to = "word", values_to = "n") |>
  slice_max(n, n = 10, by = doc_id, with_ties = FALSE) |>
  arrange(doc_id, desc(n))

print(top_words, n = Inf)

# 3. CSR theme dictionary ------------------------------------------------------
theme_dict <- dictionary(list(
  education   = c("education*", "school*", "scholarship*", "student*", "literacy", "learning"),
  health      = c("health*", "hospital*", "medical", "covid*", "wellbeing", "nutrition"),
  environment = c("environment*", "climate*", "carbon", "emission*", "renewable*",
                  "solar", "biodiversity", "net-zero", "netzero", "decarbon*", "ghg", "pollution"),
  inclusion   = c("inclusion", "inclusive", "sme", "smes", "msme*", "unbanked",
                  "underserved", "microfinance"),
  women       = c("women", "woman", "female*", "gender", "girl*", "diversity", "empower*"),
  community   = c("communit*", "donation*", "philanthrop*", "volunteer*", "csr", "csi",
                  "foundation", "charity", "beneficiar*"),
  ethics      = c("ethic*", "transparen*", "corrupt*", "whistleblow*", "integrity", "bribery")
))

theme_long <- dfm_lookup(dfmat, theme_dict) |>
  convert(to = "data.frame") |>
  left_join(meta, by = "doc_id") |>
  mutate(total_words = ntoken(dfmat)[doc_id]) |>
  pivot_longer(all_of(names(theme_dict)), names_to = "theme", values_to = "n") |>
  mutate(per_1000 = n / total_words * 1000)

write_csv(theme_long, "output/theme_shares.csv")

theme_long |>
  select(doc_id, theme, per_1000) |>
  pivot_wider(names_from = theme, values_from = per_1000) |>
  mutate(across(where(is.numeric), \(x) round(x, 1))) |>
  print(n = Inf, width = Inf)

# 4. Charts --------------------------------------------------------------------
p1 <- theme_long |>
  summarise(per_1000 = mean(per_1000), .by = c(bank, theme)) |>
  mutate(bank = str_to_title(bank)) |>
  ggplot(aes(x = theme, y = bank, fill = per_1000)) +
  geom_tile(colour = "white") +
  geom_text(aes(label = round(per_1000, 1)), size = 3) +
  scale_fill_gradient(low = "white", high = "darkgreen") +
  labs(title = "CSR themes in Nigerian bank sustainability reports",
       subtitle = "Theme words per 1,000 words, average of 2023 and 2024",
       x = NULL, y = NULL, fill = "per 1,000") +
  theme_minimal(base_size = 11) +
  theme(axis.text.x = element_text(angle = 30, hjust = 1))
ggsave("output/theme_heatmap.png", p1, width = 9, height = 4, dpi = 200)
print(p1)

p2 <- theme_long |>
  mutate(bank = str_to_title(bank)) |>
  ggplot(aes(x = theme, y = per_1000, fill = factor(year))) +
  geom_col(position = "dodge") +
  facet_wrap(~ bank) +
  labs(title = "Theme emphasis by year", x = NULL,
       y = "Theme words per 1,000 words", fill = "Year") +
  theme_minimal(base_size = 10) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
ggsave("output/theme_by_year.png", p2, width = 10, height = 6, dpi = 200)
print(p2)

# 5. Read some real passages to check the dictionary --------------------------
toks_raw <- corp |> tokens(remove_punct = TRUE, remove_numbers = TRUE)
set.seed(1)
kwic(toks_raw, pattern = "empower*", window = 6) |>
  as_tibble() |>
  slice_sample(n = 12) |>
  select(docname, pre, keyword, post) |>
  print(n = Inf, width = Inf)