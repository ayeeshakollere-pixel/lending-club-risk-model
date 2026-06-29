-- =====================================================================
-- 01_data_ingestion.sql  — Step 1 of 4: INGESTION
-- raw_loans (uploaded CSV) -> stg_loans (typed, parsed, surrogate key)
-- Engine: Google BigQuery (Standard SQL)
-- =====================================================================
CREATE OR REPLACE TABLE `lending_club.stg_loans` AS
SELECT
    ROW_NUMBER() OVER (ORDER BY issue_d, loan_amnt, annual_inc) AS loan_id,
    SAFE_CAST(loan_amnt   AS NUMERIC)               AS loan_amnt,
    SAFE_CAST(funded_amnt AS NUMERIC)               AS funded_amnt,
    SAFE_CAST(REGEXP_EXTRACT(term, r'(\d+)') AS INT64) AS term_months,
    SAFE_CAST(int_rate    AS NUMERIC)               AS int_rate,
    SAFE_CAST(installment AS NUMERIC)               AS installment,
    UPPER(TRIM(grade))                              AS grade,
    UPPER(TRIM(sub_grade))                          AS sub_grade,
    CASE
        WHEN emp_length LIKE '10+%' THEN 10
        WHEN emp_length LIKE '<%'   THEN 0
        ELSE SAFE_CAST(REGEXP_EXTRACT(emp_length, r'(\d+)') AS INT64)
    END                                             AS emp_length_yrs,
    CASE UPPER(TRIM(home_ownership))
        WHEN 'MORTGAGE' THEN 'MORTGAGE' WHEN 'RENT' THEN 'RENT'
        WHEN 'OWN' THEN 'OWN' ELSE 'OTHER'
    END                                             AS home_ownership,
    SAFE_CAST(annual_inc AS NUMERIC)                AS annual_inc,
    INITCAP(TRIM(verification_status))              AS verification_status,
    LOWER(TRIM(purpose))                            AS purpose,
    UPPER(TRIM(addr_state))                         AS addr_state,
    INITCAP(TRIM(application_type))                 AS application_type,
    SAFE.PARSE_DATE('%b-%Y', issue_d)               AS issue_dt,
    SAFE.PARSE_DATE('%b-%Y', earliest_cr_line)      AS earliest_cr_dt,
    SAFE_CAST(dti                  AS NUMERIC)      AS dti,
    SAFE_CAST(delinq_2yrs          AS INT64)        AS delinq_2yrs,
    SAFE_CAST(inq_last_6mths       AS INT64)        AS inq_last_6mths,
    SAFE_CAST(open_acc             AS INT64)        AS open_acc,
    SAFE_CAST(pub_rec              AS INT64)        AS pub_rec,
    SAFE_CAST(revol_bal            AS NUMERIC)      AS revol_bal,
    SAFE_CAST(revol_util           AS NUMERIC)      AS revol_util,
    SAFE_CAST(total_acc            AS INT64)        AS total_acc,
    SAFE_CAST(mort_acc             AS INT64)        AS mort_acc,
    SAFE_CAST(pub_rec_bankruptcies AS INT64)        AS pub_rec_bankruptcies,
    SAFE_CAST(tot_cur_bal          AS NUMERIC)      AS tot_cur_bal,
    TRIM(loan_status)                               AS loan_status
FROM `lending_club.raw_loans`;

-- Null / quality profile on the columns that matter for modelling.
SELECT
    COUNT(*) AS total_rows,
    ROUND(100 * COUNTIF(annual_inc     IS NULL) / COUNT(*), 2) AS pct_null_income,
    ROUND(100 * COUNTIF(dti            IS NULL) / COUNT(*), 2) AS pct_null_dti,
    ROUND(100 * COUNTIF(issue_dt       IS NULL) / COUNT(*), 2) AS pct_null_issue_dt,
    ROUND(100 * COUNTIF(emp_length_yrs IS NULL) / COUNT(*), 2) AS pct_null_emp_length,
    ROUND(100 * COUNTIF(revol_util     IS NULL) / COUNT(*), 2) AS pct_null_revol_util
FROM `lending_club.stg_loans`;
