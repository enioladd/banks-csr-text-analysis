# CSR Communication in Nigerian Bank Sustainability Reports: A Text-as-Data Analysis

A small computational text analysis of how four Nigerian banks communicate corporate social responsibility (CSR) in their annual sustainability reports for 2023 and 2024. Built in R with `quanteda`.

## Research questions
1. Which CSR themes (environment, women's empowerment, education, health, financial inclusion, community, ethics) get the most space in Nigerian banks' sustainability reports?
2. Do banks differ in what they emphasise?
3. Did emphasis change between the 2023 and 2024 reports?

## Data
Eight standalone sustainability reports, one per bank per year:

| Bank | 2023 | 2024 |
|---|---|---|
| Access Holdings | yes | yes |
| FirstBank (First HoldCo) | yes | yes |
| Stanbic IBTC | yes | yes |
| UBA | yes | yes |

Reports were downloaded as PDFs from the banks' sustainability websites. The PDFs are not included in this repository because the banks hold the copyright. To reproduce the analysis, save the PDFs in `data/raw_pdfs/` named `bank_year.pdf` (for example `uba_2023.pdf`).

**Banks left out.** Zenith Bank's PDFs contain page images with no text layer (OCR needed), GTCO's 2023 report is only 13 pages, and its 2024 file is a full annual report dominated by financial statements. Both can be added later.

## Method
1. **Text extraction**: `pdftools` reads each PDF.
2. **Cleaning** (`quanteda`): lowercase, remove punctuation, numbers, symbols, English stopwords, and a custom list of generic report words (for example "bank", "report", "sustainability").
3. **Theme dictionary**: seven hand-built word lists (education, health, environment, inclusion, women, community, ethics), using wildcard stems such as `climate*` and `empower*`.
4. **Normalisation**: dictionary hits divided by each report's total cleaned words and multiplied by 1,000, so reports of different length are comparable. The unit is theme words per 1,000 words.
5. **Validation**: sampled keyword-in-context passages and single-word frequencies were read to check that dictionary words carry CSR meaning.

### Dictionary revision
The first version of the dictionary was changed after inspection. The word "governance" made up about half of the "governance" theme because it appears in the phrase "environmental, social and governance" and in corporate-structure sections, so the theme was replaced by a narrower **ethics** theme (ethic*, transparen*, corrupt*, whistleblow*, integrity, bribery). The ambiguous words "energy", "green" and "waste" were removed from the environment theme. After these changes the ranking of banks on environment language was unchanged, which suggests the main finding does not depend on those words.

## Findings

![Heatmap of theme emphasis by bank](output/theme_heatmap.png)

![Theme emphasis by bank and year](output/theme_by_year.png)

Theme words per 1,000 words (average of 2023 and 2024):

| Bank | Environment | Women | Community | Education | Health | Inclusion | Ethics |
|---|---|---|---|---|---|---|---|
| UBA | 29.2 | 9.5 | 10.6 | 4.4 | 5.2 | 4.2 | 3.3 |
| Access | 24.8 | 6.1 | 7.0 | 5.0 | 3.6 | 3.3 | 2.9 |
| Stanbic IBTC | 17.8 | 10.7 | 7.6 | 8.1 | 6.7 | 4.8 | 5.0 |
| FirstBank | 13.0 | 15.1 | 9.7 | 5.9 | 2.5 | 4.5 | 2.5 |

1. **Environmental language dominates.** It is the largest theme in all four banks' reports in 2024, and in three of four in 2023. UBA has the highest rate (29.2), then Access, Stanbic and FirstBank.
2. **FirstBank is the most gender-focused.** Women's empowerment was its top theme in 2023 (18.2 per 1,000 words, against 10.4 for environment). By 2024 environment led (15.6 against 12.0).
3. **Environmental emphasis rose at all four banks from 2023 to 2024**: Stanbic 15.0 to 20.5, FirstBank 10.4 to 15.6, Access 23.5 to 26.0, UBA 28.8 to 29.5 (a small change). Several 2024 reports mention the ISSB climate-disclosure standards (IFRS S1 and S2), and the phrase "climate-related" was among the most frequent environment terms, but this analysis does not test whether the standards explain the shift.
4. **Women-related language fell at three banks** (FirstBank 18.2 to 12.0, Stanbic 13.8 to 7.6, Access 8.6 to 3.7) **and rose at UBA** (7.3 to 11.7).
5. **Ethics language is rare everywhere** (1.5 to 5.1 per 1,000 words), though the dictionary is narrow.

## Limitations
- Eight reports from four banks is a small sample, so the results are descriptive. No statistical tests were run.
- Dictionary methods count words, not meaning. Validation was by reading samples, not a full human-coded benchmark.
- Access's 2024 report is less than half the length of its 2023 report (10,879 against 22,664 words), and most themes other than environment fall in it. This may reflect a shorter, more focused report instead of lower commitment.
- Reports are the banks' own communication. The analysis describes what banks say, not what they do.
- Low ethics scores may reflect vocabulary (for example "code of conduct"), which the dictionary does not cover.
- PDF layout can introduce noise (headings, captions, tables) into extracted text.

## Reproduce
1. Install R packages: `tidyverse`, `pdftools`, `quanteda`, `quanteda.textstats`.
2. Put the eight PDFs in `data/raw_pdfs/`.
3. Run in order: `01_build_corpus.R` (builds the corpus), `02_analysis.R` (theme scores and charts; writes to `output/`), and optionally `03_check_dictionary.R` (prints sample passages and word frequencies for checking the dictionary).

## Next steps
- Add Zenith Bank (OCR) and GTCO.
- Add a structural topic model to find themes from the data instead of a hand-built dictionary.
- Validate the dictionary against a human-coded sample of passages.
- Extend to earlier years.
