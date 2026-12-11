"""Reproducible cleaning of the PORTAL trial workbook.
Run: python clean_data.py sub_mittsh.xlsx --output-dir .
Dependencies: pandas, openpyxl (Excel reader).
Source: https://data.mendeley.com/datasets/dd32z9ms3s/1
"""
import argparse
from pathlib import Path
import re
import unicodedata
import pandas as pd

def sql_name(value):
    value = unicodedata.normalize("NFKC", str(value)).lower()
    return re.sub(r"[^a-z0-9]+", "_", value).strip("_")

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("--output-dir", type=Path, default=Path("."))
    args = parser.parse_args()
    args.output_dir.mkdir(parents=True, exist_ok=True)
    # Read headers as data so duplicated and case-sensitive names are preserved.
    raw = pd.read_excel(args.source, sheet_name="Print 1 - Data Set SUB.MITTS",
                        header=None, keep_default_na=False)
    assert raw.shape == (255, 64), "Unexpected source dimensions"
    headers = raw.iloc[0].tolist()
    data = raw.iloc[1:].reset_index(drop=True).copy()
    assert headers[9] == headers[28] == "PBD"
    assert headers[3] == "bmi" and headers[31] == "BMI"
    assert data[9].equals(data[28]), "PBD columns differ: review before dropping"
    assert data[0].is_unique and data[0].notna().all()
    assert not data[0].eq("").any()
    names = [sql_name(h) for h in headers]
    overrides = {
        0: "patient_id", 3: "bmi_value", 14: "surgery_group",
        26: "tre", 31: "bmi_binary_code", 43: "preoperative_cost",
        44: "postoperative_cost", 63: "clavien_dindo_ge_iiia",
        55: "mortality_30_day", 56: "mortality_90_day",
        62: "morbidity_30_day_max_grade"
    }
    for i, name in overrides.items():
        names[i] = name
    # Convert exact full-stop markers to null; never impute outcomes.
    dots = data.eq(".").sum()
    blanks = data.eq("").sum()
    data = data.replace({".": pd.NA, "": pd.NA})
    keep = [i for i in range(len(headers)) if i != 28]
    clean = data[keep].copy()
    clean.columns = [names[i] for i in keep]
    assert clean.columns.is_unique
    for name in clean.columns:
        if name not in {"surgery_group", "tre"}:
            numeric = pd.to_numeric(clean[name], errors="raise")
            if numeric.dropna().mod(1).eq(0).all():
                clean[name] = numeric.astype("Int64")
            else:
                clean[name] = numeric.astype("Float64")
        else:
            clean[name] = clean[name].astype("string")
            assert set(clean[name].dropna()) <= {"RPD", "OPD"}
    assert len(clean) == 254 and clean.shape[1] == 63
    assert clean.patient_id.is_unique and clean.patient_id.notna().all()
    assert set(clean.readmission.unique()) <= {0, 1}
    assert (clean.readmission_los.isna() == clean.readmission.eq(0)).all()
    assert (clean.readmission_cost.isna() == clean.readmission.eq(0)).all()
    group_differences = int(clean.surgery_group.ne(clean.tre).sum())
    group_counts = clean.surgery_group.value_counts().to_dict()
    tre_counts = clean.tre.value_counts().to_dict()
    clean.to_csv(args.output_dir / "robotic_surgery_cleaned.csv", index=False, na_rep="")
    mapping = pd.DataFrame([
        {"source_column_position": i+1, "source_header": str(h).replace("\n"," "),
         "cleaned_header": names[i] if i in keep else "",
         "action": "Removed: identical to column 10" if i == 28 else "Retained",
         "full_stop_count": int(dots[i]), "empty_string_count": int(blanks[i]),
         "missing_after_cleaning": int(clean[names[i]].isna().sum()) if i in keep else "",
         "pandas_dtype": str(clean[names[i]].dtype) if i in keep else ""}
        for i,h in enumerate(headers)])
    mapping.to_csv(args.output_dir / "column_mapping.csv", index=False)
    lines = [
        "# Stage 1: Python data cleaning", "",
        "Source: PORTAL trial workbook `sub_mittsh.xlsx`, sheet `Print 1 - Data Set SUB.MITTS`.",
        "Dataset landing page: https://data.mendeley.com/datasets/dd32z9ms3s/1", "",
        "## Validation and changes", "",
        f"- Input: {len(raw)-1} patient rows, {len(headers)} columns.",
        f"- Output: {len(clean)} patient rows, {len(clean.columns)} columns.",
        "- No patient records removed; patient IDs are unique and non-null.",
        "- Original workbook unchanged; only the populated source sheet was used.",
        "- Standardised headers to SQL-compatible lowercase snake_case.",
        "- Removed second PBD column after verifying exact equality across all records.",
        "- Retained measured BMI and binary BMI code separately; coding meaning to be confirmed.",
        f"- Converted {int(dots.sum())} exact full-stop markers to null, and {int(blanks.sum())} empty strings to null.",
        f"- Nulls: {int(clean.isna().sum().sum())}; no imputation, outlier deletion or clinical recoding.",
        "- Readmission length of stay and cost: 236 nulls each, all in patients with readmission=0; keep as not applicable, not zero.",
        "- EQ-5D utility index: one null at 90 days and two at 180 days.",
        f"- Source Group counts: {group_counts}; tre counts: {tre_counts}.",
        f"- Group and tre disagree in {group_differences} patients; both retained pending confirmation of allocation vs treatment coding.",
        "- Numeric columns converted to nullable integer or decimal-compatible values; group codes remain text.",
        "", "## Before clinical analysis", "",
        "- Confirm Group/tre definitions, BMI code, sex coding, censoring, clinical codes, units and cost currency against the publication/data dictionary.",
        "- Recovery-time comparisons may require censoring-aware methods; do not interpret simple averages as trial effect estimates.",
        "- Import empty CSV fields as SQL NULL; confirm SQL data types (especially decimal precision and cost fields).",
        "- This is a technical cleaning pass, not a clinical validation or completed SQL import.",
        "- Cite the original dataset and publication; verify reuse conditions before publishing patient-level files. Prefer sharing code and aggregate results publicly.",
        "", "## Reproduce", "",
        "Install dependencies: `python -m pip install pandas openpyxl`",
        "",
        "Run: `python clean_data.py sub_mittsh.xlsx --output-dir .`",
        "",
        "`column_mapping.csv` records every original field, renamed field, missing count and inferred pandas dtype."
    ]
    (args.output_dir / "data_cleaning_report.md").write_text("\n".join(lines)+"\n", encoding="utf-8")
    print(f"Validated {len(clean)} rows and {len(clean.columns)} columns; {int(dots.sum())} full stops converted to null.")

if __name__ == "__main__":
    main()
