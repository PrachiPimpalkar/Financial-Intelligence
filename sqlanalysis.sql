USE financial_intelligence;

SELECT COUNT(*) AS total_records
FROM financial_data;

#How many financial records are available for each financial year?
SELECT
    financial_year,
    financial_metric,
    amount
FROM financial_data
WHERE financial_metric IN (
    'Revenue from Operations',
    'Profit Before Tax',
    'Profit After Tax'
)
ORDER BY financial_year, financial_metric;




#profit metrics
SELECT
    financial_year,
    financial_metric,
    amount
FROM financial_data
WHERE financial_metric LIKE '%Profit%'
ORDER BY financial_year;



#Business question: How did revenue and profit before tax change from FY2025 to FY2026?
SELECT
    financial_metric,
    SUM(CASE
        WHEN financial_year = 'FY2025' THEN amount
        ELSE 0
    END) AS FY2025,

    SUM(CASE
        WHEN financial_year = 'FY2026' THEN amount
        ELSE 0
    END) AS FY2026,

    ROUND(
        (
            SUM(CASE WHEN financial_year = 'FY2026' THEN amount ELSE 0 END)
            -
            SUM(CASE WHEN financial_year = 'FY2025' THEN amount ELSE 0 END)
        )
        /
        NULLIF(SUM(CASE WHEN financial_year = 'FY2025' THEN amount ELSE 0 END), 0)
        * 100, 2
    ) AS Growth_Percentage

FROM financial_data
WHERE financial_metric IN (
    'Revenue from Operations',
    'Profit Before Tax'
)
GROUP BY financial_metric;



#Business question: Which expenses contribute most to the company's total expenses?
SELECT
    financial_year,
    financial_metric,
    amount,
    ROUND(
        amount / (
            SELECT total.amount
            FROM financial_data AS total
            WHERE total.financial_year = fd.financial_year
            AND total.financial_metric = 'Total Expenses'
        ) * 100,
        2
    ) AS Expense_Percentage
FROM financial_data AS fd
WHERE financial_metric IN (
    'Employee Benefit Expenses',
    'Depreciation and Amortization',
    'Finance Cost'
)
ORDER BY financial_year, amount DESC;




#Business question: What percentage of revenue does the company retain as profit before tax?
SELECT
    financial_year,

    SUM(CASE
        WHEN financial_metric = 'Revenue from Operations'
        THEN amount ELSE 0
    END) AS Revenue,

    SUM(CASE
        WHEN financial_metric = 'Profit Before Tax'
        THEN amount ELSE 0
    END) AS Profit_Before_Tax,

    ROUND(
        SUM(CASE
            WHEN financial_metric = 'Profit Before Tax'
            THEN amount ELSE 0
        END)
        /
        NULLIF(SUM(CASE
            WHEN financial_metric = 'Revenue from Operations'
            THEN amount ELSE 0
        END), 0) * 100,
        2
    ) AS PBT_Margin_Percentage

FROM financial_data
GROUP BY financial_year
ORDER BY financial_year;




#revenue, expenses, PBT and PAT for each financial year.
SELECT
    financial_year,

    SUM(CASE WHEN financial_metric = 'Revenue from Operations'
        THEN amount ELSE 0 END) AS Revenue,

    SUM(CASE WHEN financial_metric = 'Total Expenses'
        THEN amount ELSE 0 END) AS Total_Expenses,

    SUM(CASE WHEN financial_metric = 'Profit Before Tax'
        THEN amount ELSE 0 END) AS PBT,

    SUM(CASE WHEN financial_metric = 'Profit After Tax'
        THEN amount ELSE 0 END) AS PAT

FROM financial_data
GROUP BY financial_year
ORDER BY financial_year;