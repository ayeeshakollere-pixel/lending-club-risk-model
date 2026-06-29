# LendingClub Default Risk — SQL Pipeline

End-to-end cloud data pipeline: raw LendingClub CSV → **BigQuery** (cleaning, validation, feature engineering) → **Looker Studio** dashboard. ~99K loans, 2007–2018 vintages.

**▶ Live dashboard:** https://datastudio.google.com/reporting/8e1c3d18-cbc1-49be-a0c6-4b40a8a7e9a2

**📄 Full case study & findings:** https://ayeeshakollere-pixel.github.io/#lending-club

---

## What's in this repo

The SQL that does the actual work — run in order in BigQuery:

| File | Builds | Purpose |
|---|---|---|
| `01_data_ingestion.sql` | `stg_loans` | Type-cast, parse dates, surrogate key, null profiling |
| `02_data_cleaning.sql` | `clean_loans` | Dedupe, validate, plausibility guards, default flag |
| `03_feature_engineering.sql` | `loan_features` | Ratios, risk bands, 0–100 composite risk score |
| `04_cohort_analysis.sql` | `cohort_default_rates` | Vintage rollup (year × quarter × grade) |
| `05_validation.sql` | — | Data-quality & model-sanity checks |

## Headline result

19.89% overall default rate (matches LendingClub's historical benchmark). Default rate rises monotonically by grade — ~6% (A) to 45%+ (G) — confirming grade is a strong, monotonic predictor.

**Stack:** Google BigQuery (Standard SQL) · Looker Studio · LendingClub public data (Kaggle).
