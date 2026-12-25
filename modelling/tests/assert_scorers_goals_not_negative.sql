-- Test: scorer records must have non-negative, non-null goal totals.
SELECT
    *
FROM {{ ref('stg_scorers') }}
WHERE goals IS NULL
   OR goals < 0
