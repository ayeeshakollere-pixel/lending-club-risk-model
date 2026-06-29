-- =====================================================================
-- 02_data_cleaning.sql — Step 2 of 4: CLEANING & VALIDATION
-- stg_loans -> clean_loans (deduped, validated, outcome flagged)
-- =====================================================================
CREATE OR REPLACE TABLE `lending_club.clean_loans` AS
WITH typed AS (
    SELECT *,
        CASE
            WHEN loan_status IN ('Charged Off','Default',
                 'Does not meet the credit policy. Status:Charged Off') THEN 1
            WHEN loan_status IN ('Fully Paid',
                 'Does not meet the credit policy. Status:Fully Paid') THEN 0
            ELSE NULL END AS is_default,
        CASE WHEN loan_status IN ('Charged Off','Default','Fully Paid',
                 'Does not meet the credit policy. Status:Charged Off',
                 'Does not meet the credit policy. Status:Fully Paid')
             THEN TRUE ELSE FALSE END AS is_completed
    FROM `lending_club.stg_loans`
),
deduped AS (
    SELECT * FROM (
        SELECT *, ROW_NUMBER() OVER (
            PARTITION BY loan_amnt, term_months, int_rate, issue_dt,
                         annual_inc, dti, addr_state, sub_grade
            ORDER BY loan_id) AS rn
        FROM typed)
    WHERE rn = 1
)
SELECT * EXCEPT(rn)
FROM deduped
WHERE loan_amnt IS NOT NULL AND loan_amnt > 0
  AND term_months IS NOT NULL AND int_rate IS NOT NULL
  AND issue_dt IS NOT NULL AND annual_inc IS NOT NULL
  AND annual_inc BETWEEN 4000 AND 5000000
  AND dti BETWEEN 0 AND 60
  AND (revol_util IS NULL OR revol_util BETWEEN 0 AND 200);

-- Validation: row count, completed loans, overall default rate, date span.
SELECT
    COUNT(*)              AS rows_after_clean,
    COUNTIF(is_completed) AS completed_loans,
    COUNTIF(is_default = 1) AS defaults,
    ROUND(100 * SAFE_DIVIDE(COUNTIF(is_default = 1),
                            COUNTIF(is_completed)), 2) AS overall_default_rate_pct,
    MIN(issue_dt) AS earliest_issue,
    MAX(issue_dt) AS latest_issue
FROM `lending_club.clean_loans`;
