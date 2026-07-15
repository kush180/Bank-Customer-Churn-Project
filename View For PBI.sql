USE BankChurnDB;

DROP TABLE IF EXISTS CustomerChurnCleaned;

SELECT 
    CustomerId,
    Geography,
    Gender,
    Age,
    Tenure,
    Balance,
    CreditScore,
    NumOfProducts,
    HasCrCard,
    IsActiveMember,
    EstimatedSalary,
    Exited,

    -- Age Group
    CASE
        WHEN Age < 30              THEN 'Under 30'
        WHEN Age BETWEEN 30 AND 40 THEN '30-40'
        WHEN Age BETWEEN 41 AND 50 THEN '41-50'
        WHEN Age BETWEEN 51 AND 60 THEN '51-60'
        ELSE                            'Above 60'
    END AS AgeGroup,

    -- Age Group Sort Order (NEW)
    CASE
        WHEN Age < 30              THEN 1
        WHEN Age BETWEEN 30 AND 40 THEN 2
        WHEN Age BETWEEN 41 AND 50 THEN 3
        WHEN Age BETWEEN 51 AND 60 THEN 4
        ELSE                            5
END AS AgeGroupOrder,

    -- Credit Score category
    CASE
        WHEN CreditScore < 580               THEN 'Poor(<580)'
        WHEN CreditScore BETWEEN 580 AND 669 THEN 'Fair(580-669)'
        WHEN CreditScore BETWEEN 670 AND 739 THEN 'Good(670-739)'
        WHEN CreditScore BETWEEN 740 AND 799 THEN 'Very Good(740-799)'
        ELSE                                      'Excellent(800+)'
    END AS CreditBand,

    -- Credit Score Sort Order (NEW)
    CASE
        WHEN CreditScore < 580               THEN 1
        WHEN CreditScore BETWEEN 580 AND 669 THEN 2
        WHEN CreditScore BETWEEN 670 AND 739 THEN 3
        WHEN CreditScore BETWEEN 740 AND 799 THEN 4
        ELSE                                      5
    END AS CreditBandOrder,

    -- Balance category
    CASE
        WHEN Balance = 0                       THEN 'Zero Balance'
        WHEN Balance < 50000                   THEN 'Low(<50K)'
        WHEN Balance BETWEEN 50000 AND 100000  THEN 'Medium(50K-100K)'
        WHEN Balance BETWEEN 100001 AND 150000 THEN 'High(100K-150K)'
        ELSE                                        'Very High(150K+)'
    END AS BalanceBucket,

    -- Member Status
    CASE
        WHEN IsActiveMember = 1 THEN 'Active'
        ELSE                         'Inactive'
    END AS MemberStatus,

    -- Customer Status
    CASE
        WHEN Exited = 1 THEN 'Churned'
        ELSE                 'Retained'
    END AS CustomerStatus,

    -- Age Segment
    CASE
        WHEN Age < 41              THEN 'Young (< 41)'
        WHEN Age BETWEEN 41 AND 60 THEN 'Middle-Aged (41-60)'
        ELSE                            'Senior (60+)'
    END AS AgeSegment
INTO CustomerChurnCleaned
FROM CustomerChurn;

DROP VIEW IF EXISTS ChurnAnalysis;
GO

CREATE VIEW ChurnAnalysis AS
SELECT
    CustomerId,
    Geography,
    Gender,
    Age,
    AgeGroup,
    AgeGroupOrder,   -- Included for Power BI sorting
    AgeSegment,
    CreditScore,
    CreditBand,
    CreditBandOrder, -- Included for Power BI sorting
    Balance,
    BalanceBucket,
    EstimatedSalary,
    Tenure,
    NumOfProducts,
    MemberStatus,
    Exited,
    CustomerStatus
FROM CustomerChurnCleaned;
GO

-- Verify view
SELECT TOP 10 * FROM ChurnAnalysis;