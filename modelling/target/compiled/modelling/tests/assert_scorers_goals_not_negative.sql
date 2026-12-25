-- Test: scorer records must have non-negative, non-null goal totals.
SELECT
    *
FROM "football"."main"."stg_scorers"
WHERE goals IS NULL
   OR goals < 0