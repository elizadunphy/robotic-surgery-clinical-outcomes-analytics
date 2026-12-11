# Stage 1: Python data cleaning

Source: PORTAL trial workbook `sub_mittsh.xlsx`, sheet `Print 1 - Data Set SUB.MITTS`.
Dataset landing page: https://data.mendeley.com/datasets/dd32z9ms3s/1

## Validation and changes

- Input: 254 patient rows, 64 columns.
- Output: 254 patient rows, 63 columns.
- No patient records removed; patient IDs are unique and non-null.
- Original workbook unchanged; only the populated source sheet was used.
- Standardised headers to SQL-compatible lowercase snake_case.
- Removed second PBD column after verifying exact equality across all records.
- Retained measured BMI and binary BMI code separately; coding meaning to be confirmed.
- Converted 475 exact full-stop markers to null, and 0 empty strings to null.
- Nulls: 475; no imputation, outlier deletion or clinical recoding.
- Readmission length of stay and cost: 236 nulls each, all in patients with readmission=0; keep as not applicable, not zero.
- EQ-5D utility index: one null at 90 days and two at 180 days.
- Source Group counts: {'RPD': 132, 'OPD': 122}; tre counts: {'RPD': 130, 'OPD': 124}.
- Group and tre disagree in 8 patients; both retained pending confirmation of allocation vs treatment coding.
- Numeric columns converted to nullable integer or decimal-compatible values; group codes remain text.

## Before clinical analysis

- Confirm Group/tre definitions, BMI code, sex coding, censoring, clinical codes, units and cost currency against the publication/data dictionary.
- Recovery-time comparisons may require censoring-aware methods; do not interpret simple averages as trial effect estimates.
- Import empty CSV fields as SQL NULL; confirm SQL data types (especially decimal precision and cost fields).
- This is a technical cleaning pass, not a clinical validation or completed SQL import.
- Cite the original dataset and publication; verify reuse conditions before publishing patient-level files. Prefer sharing code and aggregate results publicly.

## Reproduce

Install dependencies: `python -m pip install pandas openpyxl`

Run: `python clean_data.py sub_mittsh.xlsx --output-dir .`

`column_mapping.csv` records every original field, renamed field, missing count and inferred pandas dtype.
