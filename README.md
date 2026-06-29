# Default Risk Modeling on LendingClub Loan Vintages (2007–2018)

A cohort-based analysis of borrower default risk, built as an end-to-end cloud data pipeline: raw CSV → BigQuery (SQL cleaning, validation, feature engineering) → an interactive Looker Studio dashboard.

**Live dashboard:** https://datastudio.google.com/reporting/8e1c3d18-cbc1-49be-a0c6-4b40a8a7e9a2
**Author:** Ayeesha Kollere

---

## TL;DR

I took the full LendingClub loan book (2.26M records, 145 columns), engineered it down to an analytical model in SQL, and built a dashboard that answers one question: **which borrower characteristics and issuance periods predict default?**

The model is sound and the answer is clear:

- **19.89% overall default rate** across 57,420 matured loans — in line with LendingClub's known historical performance.
- **Credit grade is a strong, monotonic predictor.** Default rate climbs cleanly from ~6% (grade A) to 45%+ (grade G).
- **Vintage matters.** Loans issued into the 2014–2016 boom defaulted at higher rates than earlier, more conservative cohorts; the 2007–2009 recession-era vintages show the expected stress.
- A transparent **composite risk score** (0–100) separates the riskiest decile from the safest by a wide, consistent margin — i.e. it actually works.

---

## Research question

> For LendingClub, which combination of borrower characteristics — loan-to-income ratio, employment tenure, credit-history length, and debt-to-income ratio — most accurately separates defaulting from fully-repaid loans, and how does default risk vary across loan-origination vintages?

This is hypothesis-driven, not "what does the data show." The deliverable is a **risk model**, not a chart pack.

---

## Key findings

| Metric | Value |
|---|---|
| Loans analysed | 99,319 |
| Matured loans (Fully Paid or Charged Off) | 57,420 |
| Overall default rate | **19.89%** |
| Average loan amount | $14,969 |
| Average composite risk score (0–100) | 38.1 |
| Vintages covered | 2007–2018 |

**1. Grade is the headline signal.** Default rate rises monotonically A → G. It confirms LendingClub's own risk grading is predictive — the model validates it and quantifies the gap between tiers.

**2. Loan-to-income and employment stability add signal on top of grade.** Within grades, borrowers in the highest loan-to-income band and the lowest employment-stability tier default more often — useful for tightening automated approval rules beyond the headline grade.

**3. Vintage / seasonality.** Grouping by issue year and quarter exposes cohort-level risk drift that a pooled average hides. The recommendation that falls out: weight verification more heavily for high-volume origination periods.

---

## Data

- **Source:** LendingClub public loan dataset (Kaggle), 2,260,668 rows × 145 columns, ~1.2 GB, covering loans issued **2007–2018**.
- **Note on the date range:** the data is genuinely 2007–2018. I framed the project to match the data rather than claim a range it can't support.
- The blank `id` column in this release is handled by minting a surrogate `loan_id` in SQL.

### Sampling & grain (an honesty note)

The full 2.26M-row file exceeds BigQuery's 100 MB console-upload limit. I trimmed the 145 columns to the ~30 the model uses and took a **seeded random sample of ~100K loans** for the analytical build. The default rate on the sample (19.89%) matches the full-population benchmark, so the sample is representative.

Because of the smaller N, the cohort table is grouped at the **year × quarter × grade** grain (not an 8-dimension grain, which shattered into sub-25-loan cells and produced biased rates). This is documented in `04_cohort_analysis.sql` and `05_validation.sql`. The loan-level table `loan_features` retains every band so the dashboard can still slice by any risk factor and compute rates correctly itself.

---

## Architecture

