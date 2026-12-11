USE [Healthcare_Analytics];
GO

GO

CREATE OR ALTER VIEW dbo.vw_KPI_ReportConfig
AS
    SELECT
        CONVERT(date, '20251231', 112) AS Report_As_Of_Date,
        CONVERT(date, '20260101', 112) AS Report_End_Exclusive;
GO

CREATE OR ALTER VIEW dbo.vw_KPI_Executive
AS
WITH CalendarMonths AS
(
    SELECT DISTINCT
        DATEFROMPARTS(YEAR(TRY_CONVERT(date, d.[Date])), MONTH(TRY_CONVERT(date, d.[Date])), 1) AS Period_Start
    FROM dbo.[Date] AS d
    WHERE TRY_CONVERT(date, d.[Date]) IS NOT NULL
),
VisitMonth AS
(
    SELECT
        DATEFROMPARTS(YEAR(x.Visit_DateTime), MONTH(x.Visit_DateTime), 1) AS Period_Start,
        COUNT_BIG(DISTINCT v.Visit_ID) AS Visit_Count
    FROM dbo.Visits AS v
    CROSS APPLY (SELECT TRY_CONVERT(datetime2(0), v.Visit_DateTime) AS Visit_DateTime) AS x
    WHERE x.Visit_DateTime IS NOT NULL
    GROUP BY DATEFROMPARTS(YEAR(x.Visit_DateTime), MONTH(x.Visit_DateTime), 1)
),
MonthlySeries AS
(
    SELECT
        m.Period_Start,
        COALESCE(v.Visit_Count, CONVERT(bigint, 0)) AS Visit_Count
    FROM CalendarMonths AS m
    LEFT JOIN VisitMonth AS v ON v.Period_Start = m.Period_Start
),
MonthlyGrowth AS
(
    SELECT
        Period_Start,
        Visit_Count,
        LAG(Visit_Count) OVER (ORDER BY Period_Start) AS Previous_Month_Visits
    FROM MonthlySeries
),
DepartmentMonth AS
(
    SELECT
        DATEFROMPARTS(YEAR(x.Visit_DateTime), MONTH(x.Visit_DateTime), 1) AS Period_Start,
        LTRIM(RTRIM(v.Department_ID)) AS Department_ID,
        COALESCE(NULLIF(LTRIM(RTRIM(d.Department_Name)), N''), LTRIM(RTRIM(v.Department_ID))) AS Department_Name,
        COUNT_BIG(DISTINCT v.Visit_ID) AS Visit_Count
    FROM dbo.Visits AS v
    LEFT JOIN dbo.Departments AS d
        ON LTRIM(RTRIM(d.Department_ID)) = LTRIM(RTRIM(v.Department_ID))
    CROSS APPLY (SELECT TRY_CONVERT(datetime2(0), v.Visit_DateTime) AS Visit_DateTime) AS x
    WHERE x.Visit_DateTime IS NOT NULL
    GROUP BY
        DATEFROMPARTS(YEAR(x.Visit_DateTime), MONTH(x.Visit_DateTime), 1),
        LTRIM(RTRIM(v.Department_ID)),
        COALESCE(NULLIF(LTRIM(RTRIM(d.Department_Name)), N''), LTRIM(RTRIM(v.Department_ID)))
),
EmergencyMonth AS
(
    SELECT
        DATEFROMPARTS(YEAR(x.Visit_DateTime), MONTH(x.Visit_DateTime), 1) AS Period_Start,
        COUNT_BIG(DISTINCT CASE WHEN UPPER(LTRIM(RTRIM(v.Visit_Type))) = N'EMERGENCY' THEN v.Visit_ID END) AS Emergency_Visits,
        COUNT_BIG(DISTINCT v.Visit_ID) AS All_Visits
    FROM dbo.Visits AS v
    CROSS APPLY (SELECT TRY_CONVERT(datetime2(0), v.Visit_DateTime) AS Visit_DateTime) AS x
    WHERE x.Visit_DateTime IS NOT NULL
    GROUP BY DATEFROMPARTS(YEAR(x.Visit_DateTime), MONTH(x.Visit_DateTime), 1)
)
SELECT
    CAST(1 AS int) AS KPI_ID,
    CAST(N'Total Patients' AS nvarchar(100)) AS KPI_Name,
    CAST(1 AS int) AS Use_Case_ID,
    CAST(N'Executive Overview' AS nvarchar(100)) AS Use_Case_Name,
    CAST(N'Hospital Management; Operations Manager' AS nvarchar(250)) AS Primary_Actors,
    CAST(NULL AS date) AS Period_Start,
    CAST(NULL AS nvarchar(100)) AS Dimension_Name,
    CAST(NULL AS nvarchar(200)) AS Dimension_Value,
    CAST(COUNT_BIG(DISTINCT p.Patient_ID) AS decimal(19,4)) AS KPI_Value,
    CAST(N'Patients' AS nvarchar(24)) AS Unit,
    CAST(COUNT_BIG(DISTINCT p.Patient_ID) AS decimal(19,4)) AS Numerator,
    CAST(1 AS decimal(19,4)) AS Denominator,
    CAST(N'Unique patient records in Patients.' AS nvarchar(500)) AS Definition_Notes
FROM dbo.Patients AS p

UNION ALL

SELECT
    2, N'Total Visits', 1, N'Executive Overview', N'Hospital Management; Operations Manager',
    CAST(NULL AS date), CAST(NULL AS nvarchar(100)), CAST(NULL AS nvarchar(200)),
    CAST(COUNT_BIG(DISTINCT v.Visit_ID) AS decimal(19,4)), N'Visits',
    CAST(COUNT_BIG(DISTINCT v.Visit_ID) AS decimal(19,4)), CAST(1 AS decimal(19,4)),
    N'All recorded visits are counted, including visits with a non-completed status.'
FROM dbo.Visits AS v

UNION ALL

SELECT
    3, N'Average Visits per Patient', 1, N'Executive Overview', N'Hospital Management; Operations Manager',
    CAST(NULL AS date), CAST(NULL AS nvarchar(100)), CAST(NULL AS nvarchar(200)),
    CAST(COUNT_BIG(DISTINCT v.Visit_ID) AS decimal(19,4)) / NULLIF(CAST(COUNT_BIG(DISTINCT v.Patient_ID) AS decimal(19,4)), 0),
    N'Visits / patient',
    CAST(COUNT_BIG(DISTINCT v.Visit_ID) AS decimal(19,4)),
    CAST(COUNT_BIG(DISTINCT v.Patient_ID) AS decimal(19,4)),
    N'Visits divided by patients with at least one visit; aligns with KPI_Definitions.'
FROM dbo.Visits AS v

UNION ALL

SELECT
    4, N'Monthly Visit Growth Rate', 1, N'Executive Overview', N'Hospital Management; Operations Manager',
    g.Period_Start, N'Month', CONVERT(nvarchar(200), CONVERT(char(7), g.Period_Start, 126)),
    CAST(100.0 * (g.Visit_Count - g.Previous_Month_Visits) / NULLIF(g.Previous_Month_Visits, 0) AS decimal(19,4)),
    N'%', CAST(g.Visit_Count - g.Previous_Month_Visits AS decimal(19,4)),
    CAST(g.Previous_Month_Visits AS decimal(19,4)),
    N'Current month versus the previous calendar month. First month and zero-base comparisons return NULL.'
FROM MonthlyGrowth AS g

UNION ALL

SELECT
    5, N'Department Visit Share', 1, N'Executive Overview', N'Hospital Management; Operations Manager',
    d.Period_Start, N'Department', CONVERT(nvarchar(200), d.Department_Name),
    CAST(100.0 * d.Visit_Count / NULLIF(SUM(d.Visit_Count) OVER (PARTITION BY d.Period_Start), 0) AS decimal(19,4)),
    N'%', CAST(d.Visit_Count AS decimal(19,4)),
    CAST(SUM(d.Visit_Count) OVER (PARTITION BY d.Period_Start) AS decimal(19,4)),
    N'Department share of visits in the same month; department names come from Departments.'
FROM DepartmentMonth AS d

UNION ALL

SELECT
    6, N'Emergency Visit Rate', 1, N'Executive Overview', N'Hospital Management; Operations Manager',
    e.Period_Start, N'Visit Type', N'Emergency',
    CAST(100.0 * e.Emergency_Visits / NULLIF(e.All_Visits, 0) AS decimal(19,4)),
    N'%', CAST(e.Emergency_Visits AS decimal(19,4)), CAST(e.All_Visits AS decimal(19,4)),
    N'Emergency Visit_Type records divided by all recorded visits in the same month.'
FROM EmergencyMonth AS e;
GO

CREATE OR ALTER VIEW dbo.vw_KPI_Geographic
AS
WITH PatientCounts AS
(
    SELECT
        g.Governorate_ID,
        g.Governorate_Name_En AS Governorate_Name,
        COUNT_BIG(DISTINCT p.Patient_ID) AS Patient_Count
    FROM dbo.Governorates AS g
    LEFT JOIN dbo.Dim_Locations AS l
        ON LTRIM(RTRIM(l.Governorate_ID)) = LTRIM(RTRIM(g.Governorate_ID))
    LEFT JOIN dbo.Patients AS p
        ON LTRIM(RTRIM(p.Location_ID)) = LTRIM(RTRIM(l.Location_ID))
    GROUP BY g.Governorate_ID, g.Governorate_Name_En
),
TotalPatients AS
(
    SELECT COUNT_BIG(DISTINCT Patient_ID) AS Patient_Count
    FROM dbo.Patients
),
VisitsByGovernorate AS
(
    SELECT
        DATEFROMPARTS(YEAR(x.Visit_DateTime), MONTH(x.Visit_DateTime), 1) AS Period_Start,
        g.Governorate_Name_En AS Governorate_Name,
        COUNT_BIG(DISTINCT v.Visit_ID) AS Visit_Count
    FROM dbo.Visits AS v
    INNER JOIN dbo.Patients AS p
        ON LTRIM(RTRIM(p.Patient_ID)) = LTRIM(RTRIM(v.Patient_ID))
    INNER JOIN dbo.Dim_Locations AS l
        ON LTRIM(RTRIM(l.Location_ID)) = LTRIM(RTRIM(p.Location_ID))
    INNER JOIN dbo.Governorates AS g
        ON LTRIM(RTRIM(g.Governorate_ID)) = LTRIM(RTRIM(l.Governorate_ID))
    CROSS APPLY (SELECT TRY_CONVERT(datetime2(0), v.Visit_DateTime) AS Visit_DateTime) AS x
    WHERE x.Visit_DateTime IS NOT NULL
    GROUP BY DATEFROMPARTS(YEAR(x.Visit_DateTime), MONTH(x.Visit_DateTime), 1), g.Governorate_Name_En
),
VisitsPerPatientGovernorate AS
(
    SELECT
        g.Governorate_Name_En AS Governorate_Name,
        COUNT_BIG(DISTINCT v.Visit_ID) AS Visit_Count,
        COUNT_BIG(DISTINCT v.Patient_ID) AS Patient_Count
    FROM dbo.Visits AS v
    INNER JOIN dbo.Patients AS p
        ON LTRIM(RTRIM(p.Patient_ID)) = LTRIM(RTRIM(v.Patient_ID))
    INNER JOIN dbo.Dim_Locations AS l
        ON LTRIM(RTRIM(l.Location_ID)) = LTRIM(RTRIM(p.Location_ID))
    INNER JOIN dbo.Governorates AS g
        ON LTRIM(RTRIM(g.Governorate_ID)) = LTRIM(RTRIM(l.Governorate_ID))
    GROUP BY g.Governorate_Name_En
),
AppointmentByGovernorate AS
(
    SELECT
        DATEFROMPARTS(YEAR(x.Appointment_DateTime), MONTH(x.Appointment_DateTime), 1) AS Period_Start,
        g.Governorate_Name_En AS Governorate_Name,
        COUNT_BIG(*) AS Eligible_Appointments,
        SUM(CASE WHEN UPPER(LTRIM(RTRIM(a.Appointment_Status))) = N'CANCELLED' THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END) AS Cancelled_Appointments,
        SUM(CASE WHEN UPPER(LTRIM(RTRIM(a.Appointment_Status))) = N'NO-SHOW' THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END) AS No_Show_Appointments
    FROM dbo.Appointments AS a
    INNER JOIN dbo.Patients AS p
        ON LTRIM(RTRIM(p.Patient_ID)) = LTRIM(RTRIM(a.Patient_ID))
    INNER JOIN dbo.Dim_Locations AS l
        ON LTRIM(RTRIM(l.Location_ID)) = LTRIM(RTRIM(p.Location_ID))
    INNER JOIN dbo.Governorates AS g
        ON LTRIM(RTRIM(g.Governorate_ID)) = LTRIM(RTRIM(l.Governorate_ID))
    CROSS JOIN dbo.vw_KPI_ReportConfig AS cfg
    CROSS APPLY (SELECT TRY_CONVERT(datetime2(0), a.Appointment_DateTime) AS Appointment_DateTime) AS x
    WHERE x.Appointment_DateTime < cfg.Report_End_Exclusive
      AND UPPER(LTRIM(RTRIM(a.Appointment_Status))) IN (N'COMPLETED', N'NO-SHOW', N'CANCELLED')
    GROUP BY DATEFROMPARTS(YEAR(x.Appointment_DateTime), MONTH(x.Appointment_DateTime), 1), g.Governorate_Name_En
)
SELECT
    7 AS KPI_ID, N'Patient Count by Governorate' AS KPI_Name, 2 AS Use_Case_ID, N'Geographic Distribution' AS Use_Case_Name,
    N'Operations Manager; Hospital Management' AS Primary_Actors,
    CAST(NULL AS date) AS Period_Start, N'Governorate' AS Dimension_Name, CONVERT(nvarchar(200), p.Governorate_Name) AS Dimension_Value,
    CAST(p.Patient_Count AS decimal(19,4)) AS KPI_Value, N'Patients' AS Unit,
    CAST(p.Patient_Count AS decimal(19,4)) AS Numerator, CAST(1 AS decimal(19,4)) AS Denominator,
    N'Unique patients by home governorate; includes governorates with zero patients.' AS Definition_Notes
FROM PatientCounts AS p

UNION ALL

SELECT
    8, N'Visit Count by Governorate', 2, N'Geographic Distribution', N'Operations Manager; Hospital Management',
    v.Period_Start, N'Governorate', CONVERT(nvarchar(200), v.Governorate_Name),
    CAST(v.Visit_Count AS decimal(19,4)), N'Visits', CAST(v.Visit_Count AS decimal(19,4)), CAST(1 AS decimal(19,4)),
    N'Visits assigned by the patient home governorate and visit month.'
FROM VisitsByGovernorate AS v

UNION ALL

SELECT
    9, N'Cancellation Rate by Governorate', 2, N'Geographic Distribution', N'Operations Manager; Hospital Management',
    a.Period_Start, N'Governorate', CONVERT(nvarchar(200), a.Governorate_Name),
    CAST(100.0 * a.Cancelled_Appointments / NULLIF(a.Eligible_Appointments, 0) AS decimal(19,4)), N'%',
    CAST(a.Cancelled_Appointments AS decimal(19,4)), CAST(a.Eligible_Appointments AS decimal(19,4)),
    N'Cancelled divided by Completed, No-Show, and Cancelled appointments; excludes Scheduled and dates after 2025-12-31.'
FROM AppointmentByGovernorate AS a

UNION ALL

SELECT
    10, N'No-Show Rate by Governorate', 2, N'Geographic Distribution', N'Operations Manager; Hospital Management',
    a.Period_Start, N'Governorate', CONVERT(nvarchar(200), a.Governorate_Name),
    CAST(100.0 * a.No_Show_Appointments / NULLIF(a.Eligible_Appointments, 0) AS decimal(19,4)), N'%',
    CAST(a.No_Show_Appointments AS decimal(19,4)), CAST(a.Eligible_Appointments AS decimal(19,4)),
    N'No-Show divided by Completed, No-Show, and Cancelled appointments; excludes Scheduled and dates after 2025-12-31.'
FROM AppointmentByGovernorate AS a

UNION ALL

SELECT
    11, N'Average Visits per Patient by Governorate', 2, N'Geographic Distribution', N'Operations Manager; Hospital Management',
    CAST(NULL AS date), N'Governorate', CONVERT(nvarchar(200), v.Governorate_Name),
    CAST(v.Visit_Count AS decimal(19,4)) / NULLIF(CAST(v.Patient_Count AS decimal(19,4)), 0), N'Visits / patient',
    CAST(v.Visit_Count AS decimal(19,4)), CAST(v.Patient_Count AS decimal(19,4)),
    N'All recorded visits divided by unique patients with visits in the same home governorate.'
FROM VisitsPerPatientGovernorate AS v

UNION ALL

SELECT
    12, N'Geographic Share of Total Patients', 2, N'Geographic Distribution', N'Operations Manager; Hospital Management',
    CAST(NULL AS date), N'Governorate', CONVERT(nvarchar(200), p.Governorate_Name),
    CAST(100.0 * p.Patient_Count / NULLIF(t.Patient_Count, 0) AS decimal(19,4)), N'%',
    CAST(p.Patient_Count AS decimal(19,4)), CAST(t.Patient_Count AS decimal(19,4)),
    N'Patients in each governorate divided by all patient records; location is not a distance measure.'
FROM PatientCounts AS p
CROSS JOIN TotalPatients AS t;
GO

CREATE OR ALTER VIEW dbo.vw_KPI_OperationsAdmissions
AS
WITH VisitBase AS
(
    SELECT
        v.Visit_ID,
        LTRIM(RTRIM(v.Patient_ID)) AS Patient_ID,
        UPPER(LTRIM(RTRIM(v.Visit_Status))) AS Visit_Status,
        UPPER(LTRIM(RTRIM(v.Visit_Type))) AS Visit_Type,
        x.Visit_DateTime,
        x.Check_In_DateTime,
        TRY_CONVERT(decimal(19,4), v.Wait_Time_Minutes) AS Wait_Minutes,
        TRY_CONVERT(decimal(19,4), v.Visit_Duration_Minutes) AS Visit_Duration_Minutes,
        CASE WHEN x.Visit_DateTime IS NULL THEN NULL ELSE DATEFROMPARTS(YEAR(x.Visit_DateTime), MONTH(x.Visit_DateTime), 1) END AS Period_Start
    FROM dbo.Visits AS v
    CROSS APPLY
    (
        SELECT
            TRY_CONVERT(datetime2(0), v.Visit_DateTime) AS Visit_DateTime,
            TRY_CONVERT(datetime2(0), v.Check_In_DateTime) AS Check_In_DateTime
    ) AS x
),
WaitRows AS
(
    SELECT Period_Start, Visit_ID, Visit_Type, Wait_Minutes
    FROM VisitBase
    WHERE Visit_Status = N'COMPLETED'
      AND Period_Start IS NOT NULL
      AND Wait_Minutes >= 0
),
WaitStats AS
(
    SELECT
        Period_Start,
        SUM(Wait_Minutes) AS Wait_Minute_Sum,
        COUNT_BIG(*) AS Wait_Visit_Count,
        SUM(CASE WHEN Wait_Minutes > 60 THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END) AS Long_Wait_Count,
        SUM(CASE WHEN Visit_Type = N'EMERGENCY' THEN Wait_Minutes ELSE CONVERT(decimal(19,4),0) END) AS Emergency_Wait_Sum,
        SUM(CASE WHEN Visit_Type = N'EMERGENCY' THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END) AS Emergency_Wait_Count
    FROM WaitRows
    GROUP BY Period_Start
),
WaitPercentiles AS
(
    SELECT DISTINCT
        Period_Start,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Wait_Minutes) OVER (PARTITION BY Period_Start) AS Median_Wait,
        PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY Wait_Minutes) OVER (PARTITION BY Period_Start) AS P90_Wait,
        COUNT_BIG(*) OVER (PARTITION BY Period_Start) AS Wait_Visit_Count
    FROM WaitRows
),
DurationStats AS
(
    SELECT Period_Start, SUM(Visit_Duration_Minutes) AS Duration_Sum, COUNT_BIG(*) AS Duration_Count
    FROM VisitBase
    WHERE Visit_Status = N'COMPLETED' AND Period_Start IS NOT NULL AND Visit_Duration_Minutes >= 0
    GROUP BY Period_Start
),
PeakHour AS
(
    SELECT
        Period_Start,
        DATEPART(hour, Check_In_DateTime) AS Arrival_Hour,
        COUNT_BIG(DISTINCT Visit_ID) AS Visit_Count
    FROM VisitBase
    WHERE Visit_Status = N'COMPLETED' AND Period_Start IS NOT NULL AND Check_In_DateTime IS NOT NULL
    GROUP BY Period_Start, DATEPART(hour, Check_In_DateTime)
),
AdmissionMonth AS
(
    SELECT
        DATEFROMPARTS(YEAR(x.Admission_DateTime), MONTH(x.Admission_DateTime), 1) AS Period_Start,
        COUNT_BIG(DISTINCT a.Admission_ID) AS Admission_Count
    FROM dbo.Admissions AS a
    CROSS APPLY (SELECT TRY_CONVERT(datetime2(0), a.Admission_DateTime) AS Admission_DateTime) AS x
    WHERE x.Admission_DateTime IS NOT NULL
    GROUP BY DATEFROMPARTS(YEAR(x.Admission_DateTime), MONTH(x.Admission_DateTime), 1)
),
EligibleByType AS
(
    SELECT
        DATEFROMPARTS(YEAR(x.Visit_DateTime), MONTH(x.Visit_DateTime), 1) AS Period_Start,
        UPPER(LTRIM(RTRIM(v.Visit_Type))) AS Visit_Type,
        COUNT_BIG(DISTINCT v.Visit_ID) AS Eligible_Visits,
        COUNT_BIG(DISTINCT CASE WHEN NULLIF(LTRIM(RTRIM(a.Visit_ID)), N'') IS NOT NULL THEN v.Visit_ID END) AS Admitted_Visits
    FROM dbo.Visits AS v
    LEFT JOIN dbo.Admissions AS a
        ON LTRIM(RTRIM(a.Visit_ID)) = LTRIM(RTRIM(v.Visit_ID))
    CROSS APPLY (SELECT TRY_CONVERT(datetime2(0), v.Visit_DateTime) AS Visit_DateTime) AS x
    WHERE x.Visit_DateTime IS NOT NULL
      AND UPPER(LTRIM(RTRIM(v.Visit_Status))) = N'COMPLETED'
      AND UPPER(LTRIM(RTRIM(v.Visit_Type))) IN (N'EMERGENCY', N'NEW CONSULTATION', N'PLANNED ADMISSION')
    GROUP BY DATEFROMPARTS(YEAR(x.Visit_DateTime), MONTH(x.Visit_DateTime), 1), UPPER(LTRIM(RTRIM(v.Visit_Type)))
),
EligibleAll AS
(
    SELECT
        Period_Start,
        N'ALL ELIGIBLE VISIT TYPES' AS Visit_Type,
        SUM(Eligible_Visits) AS Eligible_Visits,
        SUM(Admitted_Visits) AS Admitted_Visits
    FROM EligibleByType
    GROUP BY Period_Start
),
AdmissionRateRows AS
(
    SELECT Period_Start, Visit_Type, Eligible_Visits, Admitted_Visits FROM EligibleByType
    UNION ALL
    SELECT Period_Start, Visit_Type, Eligible_Visits, Admitted_Visits FROM EligibleAll
),
LOSRows AS
(
    SELECT
        DATEFROMPARTS(YEAR(x.Discharge_DateTime), MONTH(x.Discharge_DateTime), 1) AS Period_Start,
        TRY_CONVERT(decimal(19,4), a.Length_of_Stay_Days) AS Length_of_Stay_Days
    FROM dbo.Admissions AS a
    CROSS APPLY (SELECT TRY_CONVERT(datetime2(0), a.Discharge_DateTime) AS Discharge_DateTime) AS x
    WHERE x.Discharge_DateTime IS NOT NULL
      AND TRY_CONVERT(decimal(19,4), a.Length_of_Stay_Days) >= 0
),
LOSStats AS
(
    SELECT
        Period_Start,
        SUM(Length_of_Stay_Days) AS LOS_Sum,
        COUNT_BIG(*) AS Discharged_Admission_Count,
        SUM(CASE WHEN Length_of_Stay_Days > 7 THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END) AS Long_Stay_Count,
        SUM(CASE WHEN Length_of_Stay_Days = 0 THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END) AS Same_Day_Count
    FROM LOSRows
    GROUP BY Period_Start
)
SELECT
    13 AS KPI_ID, N'Average Waiting Time' AS KPI_Name, 3 AS Use_Case_ID, N'Operations & Admissions' AS Use_Case_Name,
    N'Department Manager; Operations Manager; Hospital Management' AS Primary_Actors,
    w.Period_Start, CAST(NULL AS nvarchar(100)) AS Dimension_Name, CAST(NULL AS nvarchar(200)) AS Dimension_Value,
    CAST(w.Wait_Minute_Sum / NULLIF(CAST(w.Wait_Visit_Count AS decimal(19,4)),0) AS decimal(19,4)) AS KPI_Value,
    N'Minutes' AS Unit, CAST(w.Wait_Minute_Sum AS decimal(19,4)) AS Numerator, CAST(w.Wait_Visit_Count AS decimal(19,4)) AS Denominator,
    N'Completed visits with a valid non-negative Wait_Time_Minutes value; LWBS and missing values excluded.' AS Definition_Notes
FROM WaitStats AS w

UNION ALL

SELECT
    14, N'Median Waiting Time', 3, N'Operations & Admissions', N'Department Manager; Operations Manager; Hospital Management',
    p.Period_Start, CAST(NULL AS nvarchar(100)), CAST(NULL AS nvarchar(200)), CAST(p.Median_Wait AS decimal(19,4)), N'Minutes',
    CAST(NULL AS decimal(19,4)), CAST(p.Wait_Visit_Count AS decimal(19,4)),
    N'Median wait among completed visits with a valid non-negative wait value.'
FROM WaitPercentiles AS p

UNION ALL

SELECT
    15, N'P90 Waiting Time', 3, N'Operations & Admissions', N'Department Manager; Operations Manager; Hospital Management',
    p.Period_Start, CAST(NULL AS nvarchar(100)), CAST(NULL AS nvarchar(200)), CAST(p.P90_Wait AS decimal(19,4)), N'Minutes',
    CAST(NULL AS decimal(19,4)), CAST(p.Wait_Visit_Count AS decimal(19,4)),
    N'90th percentile of valid completed-visit wait times; describes the upper tail, not a service target.'
FROM WaitPercentiles AS p

UNION ALL

SELECT
    16, N'Long Waiting Rate (>60 min)', 3, N'Operations & Admissions', N'Department Manager; Operations Manager; Hospital Management',
    w.Period_Start, CAST(NULL AS nvarchar(100)), CAST(NULL AS nvarchar(200)),
    CAST(100.0 * w.Long_Wait_Count / NULLIF(w.Wait_Visit_Count,0) AS decimal(19,4)), N'%',
    CAST(w.Long_Wait_Count AS decimal(19,4)), CAST(w.Wait_Visit_Count AS decimal(19,4)),
    N'Waits above 60 minutes divided by valid completed-visit waits; 60 minutes is an analytical threshold.'
FROM WaitStats AS w

UNION ALL

SELECT
    17, N'Average Visit Duration', 3, N'Operations & Admissions', N'Department Manager; Operations Manager; Hospital Management',
    d.Period_Start, CAST(NULL AS nvarchar(100)), CAST(NULL AS nvarchar(200)),
    CAST(d.Duration_Sum / NULLIF(CAST(d.Duration_Count AS decimal(19,4)),0) AS decimal(19,4)), N'Minutes',
    CAST(d.Duration_Sum AS decimal(19,4)), CAST(d.Duration_Count AS decimal(19,4)),
    N'Completed visits with a valid non-negative Visit_Duration_Minutes value; excludes inpatient time after admission.'
FROM DurationStats AS d

UNION ALL

SELECT
    18, N'Emergency Waiting Time', 3, N'Operations & Admissions', N'Department Manager; Operations Manager; Hospital Management',
    w.Period_Start, N'Visit Type', N'Emergency',
    CAST(w.Emergency_Wait_Sum / NULLIF(CAST(w.Emergency_Wait_Count AS decimal(19,4)),0) AS decimal(19,4)), N'Minutes',
    CAST(w.Emergency_Wait_Sum AS decimal(19,4)), CAST(w.Emergency_Wait_Count AS decimal(19,4)),
    N'Average valid wait for completed visits with Visit_Type = Emergency.'
FROM WaitStats AS w
WHERE w.Emergency_Wait_Count > 0

UNION ALL

SELECT
    19, N'Peak Hour Visit Volume', 3, N'Operations & Admissions', N'Department Manager; Operations Manager; Hospital Management',
    h.Period_Start, N'Arrival Hour', RIGHT(N'0' + CONVERT(nvarchar(2), h.Arrival_Hour), 2) + N':00',
    CAST(h.Visit_Count AS decimal(19,4)), N'Visits', CAST(h.Visit_Count AS decimal(19,4)), CAST(1 AS decimal(19,4)),
    N'Completed visits grouped by Check_In_DateTime hour, which represents arrival time; sort KPI_Value descending to find peaks.'
FROM PeakHour AS h

UNION ALL

SELECT
    20, N'Total Admissions', 3, N'Operations & Admissions', N'Department Manager; Operations Manager; Hospital Management',
    a.Period_Start, CAST(NULL AS nvarchar(100)), CAST(NULL AS nvarchar(200)),
    CAST(a.Admission_Count AS decimal(19,4)), N'Admissions', CAST(a.Admission_Count AS decimal(19,4)), CAST(1 AS decimal(19,4)),
    N'Unique admissions by Admission_DateTime month.'
FROM AdmissionMonth AS a

UNION ALL

SELECT
    21, N'Admission Rate', 3, N'Operations & Admissions', N'Department Manager; Operations Manager; Hospital Management',
    r.Period_Start, N'Visit Type', CONVERT(nvarchar(200), r.Visit_Type),
    CAST(100.0 * r.Admitted_Visits / NULLIF(r.Eligible_Visits,0) AS decimal(19,4)), N'%',
    CAST(r.Admitted_Visits AS decimal(19,4)), CAST(r.Eligible_Visits AS decimal(19,4)),
    N'Distinct admitted visits divided by completed Emergency, New Consultation, or Planned Admission visits. Planned Admission is displayed separately because admission is expected by design.'
FROM AdmissionRateRows AS r

UNION ALL

SELECT
    22, N'Average Length of Stay', 3, N'Operations & Admissions', N'Department Manager; Operations Manager; Hospital Management',
    l.Period_Start, CAST(NULL AS nvarchar(100)), CAST(NULL AS nvarchar(200)),
    CAST(l.LOS_Sum / NULLIF(CAST(l.Discharged_Admission_Count AS decimal(19,4)),0) AS decimal(19,4)), N'Days',
    CAST(l.LOS_Sum AS decimal(19,4)), CAST(l.Discharged_Admission_Count AS decimal(19,4)),
    N'Discharged admissions with valid non-negative Length_of_Stay_Days; still-admitted episodes are excluded.'
FROM LOSStats AS l

UNION ALL

SELECT
    23, N'Long Stay Rate (>7 days)', 3, N'Operations & Admissions', N'Department Manager; Operations Manager; Hospital Management',
    l.Period_Start, CAST(NULL AS nvarchar(100)), CAST(NULL AS nvarchar(200)),
    CAST(100.0 * l.Long_Stay_Count / NULLIF(l.Discharged_Admission_Count,0) AS decimal(19,4)), N'%',
    CAST(l.Long_Stay_Count AS decimal(19,4)), CAST(l.Discharged_Admission_Count AS decimal(19,4)),
    N'Discharged admissions above 7 days divided by discharged admissions; 7 days is an analytical threshold.'
FROM LOSStats AS l

UNION ALL

SELECT
    24, N'Same-Day Discharge Rate', 3, N'Operations & Admissions', N'Department Manager; Operations Manager; Hospital Management',
    l.Period_Start, CAST(NULL AS nvarchar(100)), CAST(NULL AS nvarchar(200)),
    CAST(100.0 * l.Same_Day_Count / NULLIF(l.Discharged_Admission_Count,0) AS decimal(19,4)), N'%',
    CAST(l.Same_Day_Count AS decimal(19,4)), CAST(l.Discharged_Admission_Count AS decimal(19,4)),
    N'Discharged admissions with LOS = 0 divided by valid discharged admissions; uses the project midnight-count convention.'
FROM LOSStats AS l;
GO

CREATE OR ALTER VIEW dbo.vw_KPI_TreatmentFollowUp
AS
WITH OutcomeBase AS
(
    SELECT
        o.Outcome_ID,
        LTRIM(RTRIM(o.Patient_ID)) AS Patient_ID,
        CASE WHEN o.Follow_Up_Required = 1 THEN N'YES' ELSE N'NO' END AS Follow_Up_Required,
        UPPER(LTRIM(RTRIM(o.Outcome_Status))) AS Outcome_Status,
        TRY_CONVERT(datetime2(0), o.Outcome_Date) AS Outcome_DateTime,
        TRY_CONVERT(date, o.Follow_Up_Date) AS Follow_Up_Date
    FROM dbo.Treatment_Outcomes AS o
),
FollowUpByMonth AS
(
    SELECT
        DATEFROMPARTS(YEAR(Outcome_DateTime), MONTH(Outcome_DateTime), 1) AS Period_Start,
        COUNT_BIG(*) AS Outcome_Count,
        SUM(CASE WHEN Follow_Up_Required = N'YES' THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END) AS Follow_Up_Required_Count
    FROM OutcomeBase
    WHERE Outcome_DateTime IS NOT NULL
    GROUP BY DATEFROMPARTS(YEAR(Outcome_DateTime), MONTH(Outcome_DateTime), 1)
),
DueFollowUps AS
(
    SELECT
        o.Outcome_ID,
        o.Patient_ID,
        o.Follow_Up_Date,
        DATEFROMPARTS(YEAR(o.Follow_Up_Date), MONTH(o.Follow_Up_Date), 1) AS Period_Start,
        cfg.Report_As_Of_Date
    FROM OutcomeBase AS o
    CROSS JOIN dbo.vw_KPI_ReportConfig AS cfg
    WHERE o.Follow_Up_Required = N'YES'
      AND o.Follow_Up_Date IS NOT NULL
      AND o.Follow_Up_Date <= cfg.Report_As_Of_Date
),
DueFollowUpFlags AS
(
    SELECT
        d.Outcome_ID,
        d.Period_Start,
        CASE WHEN f.Visit_ID IS NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END AS Is_Open_Overdue
    FROM DueFollowUps AS d
    OUTER APPLY
    (
        SELECT TOP (1) v.Visit_ID
        FROM dbo.Visits AS v
        WHERE LTRIM(RTRIM(v.Patient_ID)) = d.Patient_ID
          AND UPPER(LTRIM(RTRIM(v.Visit_Type))) = N'FOLLOW-UP'
          AND UPPER(LTRIM(RTRIM(v.Visit_Status))) = N'COMPLETED'
          AND TRY_CONVERT(date, v.Visit_DateTime) >= d.Follow_Up_Date
          AND TRY_CONVERT(date, v.Visit_DateTime) <= d.Report_As_Of_Date
    ) AS f
),
OverdueByMonth AS
(
    SELECT
        d.Period_Start,
        COUNT_BIG(*) AS Due_Follow_Up_Count,
        SUM(d.Is_Open_Overdue) AS Open_Overdue_Count
    FROM DueFollowUpFlags AS d
    GROUP BY d.Period_Start
),
DayCareByMonth AS
(
    SELECT
        DATEFROMPARTS(YEAR(x.Visit_DateTime), MONTH(x.Visit_DateTime), 1) AS Period_Start,
        COUNT_BIG(DISTINCT v.Visit_ID) AS Completed_Day_Care_Visits,
        COUNT_BIG(DISTINCT CASE WHEN UPPER(LTRIM(RTRIM(o.Outcome_Status))) LIKE N'CHEMOTHERAPY DEFERRED%' THEN v.Visit_ID END) AS Deferred_Visits
    FROM dbo.Visits AS v
    LEFT JOIN dbo.Treatment_Outcomes AS o
        ON LTRIM(RTRIM(o.Visit_ID)) = LTRIM(RTRIM(v.Visit_ID))
    CROSS APPLY (SELECT TRY_CONVERT(datetime2(0), v.Visit_DateTime) AS Visit_DateTime) AS x
    WHERE x.Visit_DateTime IS NOT NULL
      AND UPPER(LTRIM(RTRIM(v.Visit_Type))) = N'DAY CARE CHEMOTHERAPY'
      AND UPPER(LTRIM(RTRIM(v.Visit_Status))) = N'COMPLETED'
    GROUP BY DATEFROMPARTS(YEAR(x.Visit_DateTime), MONTH(x.Visit_DateTime), 1)
)
SELECT
    25 AS KPI_ID, N'Follow-up Required Rate' AS KPI_Name, 4 AS Use_Case_ID, N'Treatment Outcomes & Follow-up' AS Use_Case_Name,
    N'Doctors & Medical Staff; Hospital Management' AS Primary_Actors,
    f.Period_Start, CAST(NULL AS nvarchar(100)) AS Dimension_Name, CAST(NULL AS nvarchar(200)) AS Dimension_Value,
    CAST(100.0 * f.Follow_Up_Required_Count / NULLIF(f.Outcome_Count,0) AS decimal(19,4)) AS KPI_Value,
    N'%' AS Unit, CAST(f.Follow_Up_Required_Count AS decimal(19,4)) AS Numerator, CAST(f.Outcome_Count AS decimal(19,4)) AS Denominator,
    N'Outcomes marked Follow_Up_Required = Yes divided by all outcomes; the source marks about 99% Yes, so interpret as workload rather than discrimination.' AS Definition_Notes
FROM FollowUpByMonth AS f

UNION ALL

SELECT
    26, N'Overdue Follow-up Rate (Proxy)', 4, N'Treatment Outcomes & Follow-up', N'Doctors & Medical Staff; Hospital Management',
    o.Period_Start, CAST(NULL AS nvarchar(100)), CAST(NULL AS nvarchar(200)),
    CAST(100.0 * o.Open_Overdue_Count / NULLIF(o.Due_Follow_Up_Count,0) AS decimal(19,4)), N'%',
    CAST(o.Open_Overdue_Count AS decimal(19,4)), CAST(o.Due_Follow_Up_Count AS decimal(19,4)),
    N'Proxy: due follow-ups by 2025-12-31 with no completed Follow-up visit on/after the due date by that date. The source has no direct completion link.'
FROM OverdueByMonth AS o

UNION ALL

SELECT
    27, N'Chemotherapy Deferral Rate', 4, N'Treatment Outcomes & Follow-up', N'Doctors & Medical Staff; Hospital Management',
    d.Period_Start, N'Visit Type', N'Day Care Chemotherapy',
    CAST(100.0 * d.Deferred_Visits / NULLIF(d.Completed_Day_Care_Visits,0) AS decimal(19,4)), N'%',
    CAST(d.Deferred_Visits AS decimal(19,4)), CAST(d.Completed_Day_Care_Visits AS decimal(19,4)),
    N'Outcome_Status beginning with Chemotherapy Deferred divided by completed day-care chemotherapy visits; simulated clinical rules only.'
FROM DayCareByMonth AS d;
GO

CREATE OR ALTER VIEW dbo.vw_KPI_Financial
AS
WITH PaymentRows AS
(
    SELECT
        x.Service_Date,
        DATEFROMPARTS(YEAR(x.Service_Date), MONTH(x.Service_Date), 1) AS Period_Start,
        NULLIF(LTRIM(RTRIM(p.Visit_ID)), N'') AS Visit_ID,
        x.Gross_Amount,
        x.Insurance_Coverage,
        x.Patient_Paid,
        x.Outstanding_Balance
    FROM dbo.Payments AS p
    CROSS APPLY
    (
        SELECT
            TRY_CONVERT(date, p.Service_Date) AS Service_Date,
            TRY_CONVERT(decimal(19,4), p.Gross_Amount_EGP) AS Gross_Amount,
            TRY_CONVERT(decimal(19,4), p.Insurance_Coverage_EGP) AS Insurance_Coverage,
            TRY_CONVERT(decimal(19,4), p.Patient_Paid_EGP) AS Patient_Paid,
            TRY_CONVERT(decimal(19,4), p.Outstanding_Balance_EGP) AS Outstanding_Balance
    ) AS x
    WHERE x.Service_Date IS NOT NULL
      AND x.Gross_Amount IS NOT NULL
      AND x.Insurance_Coverage IS NOT NULL
      AND x.Patient_Paid IS NOT NULL
      AND x.Outstanding_Balance IS NOT NULL
),
PaymentMonth AS
(
    SELECT
        Period_Start,
        SUM(Gross_Amount) AS Gross_Amount,
        SUM(Insurance_Coverage) AS Insurance_Coverage,
        SUM(Patient_Paid) AS Patient_Paid,
        SUM(Gross_Amount - Insurance_Coverage) AS Family_Responsibility,
        SUM(Outstanding_Balance) AS Outstanding_Balance,
        SUM(CASE WHEN Visit_ID IS NOT NULL THEN Gross_Amount ELSE CONVERT(decimal(19,4),0) END) AS Visit_Gross_Amount,
        COUNT_BIG(DISTINCT Visit_ID) AS Billed_Visit_Count
    FROM PaymentRows
    GROUP BY Period_Start
)
SELECT
    28 AS KPI_ID, N'Total Gross Revenue (Synthetic)' AS KPI_Name, 5 AS Use_Case_ID, N'Financial & Insurance' AS Use_Case_Name,
    N'Finance Department; Hospital Management' AS Primary_Actors,
    p.Period_Start, CAST(NULL AS nvarchar(100)) AS Dimension_Name, CAST(NULL AS nvarchar(200)) AS Dimension_Value,
    CAST(p.Gross_Amount AS decimal(19,4)) AS KPI_Value, N'EGP (synthetic)' AS Unit,
    CAST(p.Gross_Amount AS decimal(19,4)) AS Numerator, CAST(1 AS decimal(19,4)) AS Denominator,
    N'Sum of Gross_Amount_EGP by Service_Date month; all amounts are simulated, not real hospital revenue.' AS Definition_Notes
FROM PaymentMonth AS p

UNION ALL

SELECT
    29, N'Average Cost per Visit (Synthetic)', 5, N'Financial & Insurance', N'Finance Department; Hospital Management',
    p.Period_Start, CAST(NULL AS nvarchar(100)), CAST(NULL AS nvarchar(200)),
    CAST(p.Visit_Gross_Amount / NULLIF(CAST(p.Billed_Visit_Count AS decimal(19,4)),0) AS decimal(19,4)), N'EGP / visit',
    CAST(p.Visit_Gross_Amount AS decimal(19,4)), CAST(p.Billed_Visit_Count AS decimal(19,4)),
    N'Gross amounts for payments linked to visits divided by distinct billed Visit_ID values; avoids counting a visit once per billing line.'
FROM PaymentMonth AS p

UNION ALL

SELECT
    30, N'Insurance Coverage Ratio', 5, N'Financial & Insurance', N'Finance Department; Hospital Management',
    p.Period_Start, CAST(NULL AS nvarchar(100)), CAST(NULL AS nvarchar(200)),
    CAST(100.0 * p.Insurance_Coverage / NULLIF(p.Gross_Amount,0) AS decimal(19,4)), N'%',
    CAST(p.Insurance_Coverage AS decimal(19,4)), CAST(p.Gross_Amount AS decimal(19,4)),
    N'Sum of insurance coverage divided by gross billed amount.'
FROM PaymentMonth AS p

UNION ALL

SELECT
    31, N'Patient Contribution Rate', 5, N'Financial & Insurance', N'Finance Department; Hospital Management',
    p.Period_Start, CAST(NULL AS nvarchar(100)), CAST(NULL AS nvarchar(200)),
    CAST(100.0 * p.Family_Responsibility / NULLIF(p.Gross_Amount,0) AS decimal(19,4)), N'%',
    CAST(p.Family_Responsibility AS decimal(19,4)), CAST(p.Gross_Amount AS decimal(19,4)),
    N'Family responsibility = Gross_Amount_EGP - Insurance_Coverage_EGP; this is not the amount already paid.'
FROM PaymentMonth AS p

UNION ALL

SELECT
    32, N'Collection Rate', 5, N'Financial & Insurance', N'Finance Department; Hospital Management',
    p.Period_Start, CAST(NULL AS nvarchar(100)), CAST(NULL AS nvarchar(200)),
    CAST(100.0 * p.Patient_Paid / NULLIF(p.Family_Responsibility,0) AS decimal(19,4)), N'%',
    CAST(p.Patient_Paid AS decimal(19,4)), CAST(p.Family_Responsibility AS decimal(19,4)),
    N'Patient_Paid_EGP divided by family responsibility (gross less insurance); zero family responsibility returns NULL.'
FROM PaymentMonth AS p

UNION ALL

SELECT
    33, N'Outstanding Balance (Synthetic)', 5, N'Financial & Insurance', N'Finance Department; Hospital Management',
    p.Period_Start, CAST(NULL AS nvarchar(100)), CAST(NULL AS nvarchar(200)),
    CAST(p.Outstanding_Balance AS decimal(19,4)), N'EGP (synthetic)',
    CAST(p.Outstanding_Balance AS decimal(19,4)), CAST(1 AS decimal(19,4)),
    N'Sum of Outstanding_Balance_EGP by Service_Date month; amounts are simulated.'
FROM PaymentMonth AS p;
GO

CREATE OR ALTER VIEW dbo.vw_KPI_PatientFlow
AS
WITH AppointmentRows AS
(
    SELECT
        DATEFROMPARTS(YEAR(x.Appointment_DateTime), MONTH(x.Appointment_DateTime), 1) AS Period_Start,
        COALESCE(NULLIF(LTRIM(RTRIM(a.Appointment_Type)), N''), N'Unknown') AS Appointment_Type,
        UPPER(LTRIM(RTRIM(a.Appointment_Status))) AS Appointment_Status,
        x.Appointment_DateTime,
        x.Booking_Date,
        CASE
            WHEN x.Booking_Date IS NOT NULL
             AND x.Appointment_DateTime IS NOT NULL
             AND x.Booking_Date <= x.Appointment_DateTime
            THEN DATEDIFF(day, CONVERT(date, x.Booking_Date), CONVERT(date, x.Appointment_DateTime))
        END AS Booking_Lead_Days
    FROM dbo.Appointments AS a
    CROSS APPLY
    (
        SELECT
            TRY_CONVERT(datetime2(0), a.Appointment_DateTime) AS Appointment_DateTime,
            TRY_CONVERT(datetime2(0), a.Booking_Date) AS Booking_Date
    ) AS x
    CROSS JOIN dbo.vw_KPI_ReportConfig AS cfg
    WHERE x.Appointment_DateTime IS NOT NULL
      AND x.Appointment_DateTime < cfg.Report_End_Exclusive
),
AppointmentMonth AS
(
    SELECT
        Period_Start,
        Appointment_Type,
        COUNT_BIG(*) AS Total_Appointments,
        SUM(CASE WHEN Appointment_Status IN (N'COMPLETED', N'NO-SHOW', N'CANCELLED') THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END) AS Eligible_Appointments,
        SUM(CASE WHEN Appointment_Status = N'CANCELLED' THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END) AS Cancelled_Appointments,
        SUM(CASE WHEN Appointment_Status = N'NO-SHOW' THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END) AS No_Show_Appointments,
        SUM(CASE WHEN Appointment_Status = N'COMPLETED' THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END) AS Completed_Appointments,
        SUM(CASE WHEN Booking_Lead_Days >= 0 THEN CONVERT(decimal(19,4), Booking_Lead_Days) ELSE CONVERT(decimal(19,4),0) END) AS Booking_Lead_Day_Sum,
        SUM(CASE WHEN Booking_Lead_Days >= 0 THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END) AS Booking_Lead_Count
    FROM AppointmentRows
    GROUP BY Period_Start, Appointment_Type
)
SELECT
    34 AS KPI_ID, N'Total Appointments' AS KPI_Name, 6 AS Use_Case_ID, N'Patient Flow' AS Use_Case_Name,
    N'Operations Manager; Department Manager; Hospital Management' AS Primary_Actors,
    a.Period_Start, N'Appointment Type' AS Dimension_Name, CONVERT(nvarchar(200), a.Appointment_Type) AS Dimension_Value,
    CAST(a.Total_Appointments AS decimal(19,4)) AS KPI_Value, N'Appointments' AS Unit,
    CAST(a.Total_Appointments AS decimal(19,4)) AS Numerator, CAST(1 AS decimal(19,4)) AS Denominator,
    N'Appointment records by month and type through 2025-12-31; includes Scheduled records in the period.' AS Definition_Notes
FROM AppointmentMonth AS a

UNION ALL

SELECT
    35, N'Cancellation Rate', 6, N'Patient Flow', N'Operations Manager; Department Manager; Hospital Management',
    a.Period_Start, N'Appointment Type', CONVERT(nvarchar(200), a.Appointment_Type),
    CAST(100.0 * a.Cancelled_Appointments / NULLIF(a.Eligible_Appointments,0) AS decimal(19,4)), N'%',
    CAST(a.Cancelled_Appointments AS decimal(19,4)), CAST(a.Eligible_Appointments AS decimal(19,4)),
    N'Cancelled divided by Completed, No-Show, and Cancelled appointments; Scheduled appointments are excluded.'
FROM AppointmentMonth AS a

UNION ALL

SELECT
    36, N'No-Show Rate', 6, N'Patient Flow', N'Operations Manager; Department Manager; Hospital Management',
    a.Period_Start, N'Appointment Type', CONVERT(nvarchar(200), a.Appointment_Type),
    CAST(100.0 * a.No_Show_Appointments / NULLIF(a.Eligible_Appointments,0) AS decimal(19,4)), N'%',
    CAST(a.No_Show_Appointments AS decimal(19,4)), CAST(a.Eligible_Appointments AS decimal(19,4)),
    N'No-Show divided by Completed, No-Show, and Cancelled appointments; Scheduled appointments are excluded.'
FROM AppointmentMonth AS a

UNION ALL

SELECT
    37, N'Appointment Completion Rate', 6, N'Patient Flow', N'Operations Manager; Department Manager; Hospital Management',
    a.Period_Start, N'Appointment Type', CONVERT(nvarchar(200), a.Appointment_Type),
    CAST(100.0 * a.Completed_Appointments / NULLIF(a.Eligible_Appointments,0) AS decimal(19,4)), N'%',
    CAST(a.Completed_Appointments AS decimal(19,4)), CAST(a.Eligible_Appointments AS decimal(19,4)),
    N'Completed divided by Completed, No-Show, and Cancelled appointments; excludes Scheduled.'
FROM AppointmentMonth AS a

UNION ALL

SELECT
    38, N'Average Booking Lead Time', 6, N'Patient Flow', N'Operations Manager; Department Manager; Hospital Management',
    a.Period_Start, N'Appointment Type', CONVERT(nvarchar(200), a.Appointment_Type),
    CAST(a.Booking_Lead_Day_Sum / NULLIF(CAST(a.Booking_Lead_Count AS decimal(19,4)),0) AS decimal(19,4)), N'Days',
    CAST(a.Booking_Lead_Day_Sum AS decimal(19,4)), CAST(a.Booking_Lead_Count AS decimal(19,4)),
    N'Mean calendar days from Booking_Date to Appointment_DateTime; missing or negative lead times are excluded.'
FROM AppointmentMonth AS a
WHERE a.Booking_Lead_Count > 0;
GO

CREATE OR ALTER VIEW dbo.vw_KPI_Laboratory
AS
WITH OrderRows AS
(
    SELECT
        LTRIM(RTRIM(o.Lab_Order_ID)) AS Lab_Order_ID,
        LTRIM(RTRIM(o.Test_ID)) AS Test_ID,
        UPPER(LTRIM(RTRIM(o.Order_Status))) AS Order_Status,
        COALESCE(NULLIF(LTRIM(RTRIM(o.Priority)), N''), N'Unknown') AS Priority,
        TRY_CONVERT(datetime2(0), o.Ordered_DateTime) AS Ordered_DateTime
    FROM dbo.Lab_Orders AS o
),
OrderCompletionByMonth AS
(
    SELECT
        DATEFROMPARTS(YEAR(Ordered_DateTime), MONTH(Ordered_DateTime), 1) AS Period_Start,
        COUNT_BIG(*) AS Total_Orders,
        SUM(CASE WHEN Order_Status = N'COMPLETED' THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END) AS Completed_Orders
    FROM OrderRows
    CROSS JOIN dbo.vw_KPI_ReportConfig AS cfg
    WHERE Ordered_DateTime IS NOT NULL
      AND Ordered_DateTime < cfg.Report_End_Exclusive
    GROUP BY DATEFROMPARTS(YEAR(Ordered_DateTime), MONTH(Ordered_DateTime), 1)
),
FirstResult AS
(
    SELECT
        LTRIM(RTRIM(r.Lab_Order_ID)) AS Lab_Order_ID,
        MIN(TRY_CONVERT(datetime2(0), r.Result_DateTime)) AS First_Result_DateTime
    FROM dbo.Lab_Results AS r
    WHERE TRY_CONVERT(datetime2(0), r.Result_DateTime) IS NOT NULL
    GROUP BY LTRIM(RTRIM(r.Lab_Order_ID))
),
TurnaroundByOrder AS
(
    SELECT
        DATEFROMPARTS(YEAR(o.Ordered_DateTime), MONTH(o.Ordered_DateTime), 1) AS Period_Start,
        COALESCE(NULLIF(LTRIM(RTRIM(t.Test_Category)), N''), N'Unknown') AS Test_Category,
        o.Priority,
        DATEDIFF(minute, o.Ordered_DateTime, f.First_Result_DateTime) AS Turnaround_Minutes
    FROM OrderRows AS o
    INNER JOIN FirstResult AS f ON f.Lab_Order_ID = o.Lab_Order_ID
    INNER JOIN dbo.Lab_Tests AS t ON LTRIM(RTRIM(t.Test_ID)) = o.Test_ID
    CROSS JOIN dbo.vw_KPI_ReportConfig AS cfg
    WHERE o.Order_Status = N'COMPLETED'
      AND o.Ordered_DateTime IS NOT NULL
      AND o.Ordered_DateTime < cfg.Report_End_Exclusive
      AND f.First_Result_DateTime >= o.Ordered_DateTime
      AND f.First_Result_DateTime < cfg.Report_End_Exclusive
),
TurnaroundStats AS
(
    SELECT
        Period_Start,
        Test_Category,
        Priority,
        SUM(CONVERT(decimal(19,4), Turnaround_Minutes)) AS Turnaround_Minute_Sum,
        COUNT_BIG(*) AS Order_Count
    FROM TurnaroundByOrder
    GROUP BY Period_Start, Test_Category, Priority
)
SELECT
    39 AS KPI_ID, N'Lab Completion Rate' AS KPI_Name, 7 AS Use_Case_ID, N'Clinical & Laboratory' AS Use_Case_Name,
    N'Laboratory Manager; Doctors & Medical Staff' AS Primary_Actors,
    o.Period_Start, CAST(NULL AS nvarchar(100)) AS Dimension_Name, CAST(NULL AS nvarchar(200)) AS Dimension_Value,
    CAST(100.0 * o.Completed_Orders / NULLIF(o.Total_Orders,0) AS decimal(19,4)) AS KPI_Value, N'%' AS Unit,
    CAST(o.Completed_Orders AS decimal(19,4)) AS Numerator, CAST(o.Total_Orders AS decimal(19,4)) AS Denominator,
    N'Completed Lab_Orders divided by all Lab_Orders in the same order month; cancelled orders remain in the denominator.' AS Definition_Notes
FROM OrderCompletionByMonth AS o

UNION ALL

SELECT
    40, N'Average Lab Turnaround Time', 7, N'Clinical & Laboratory', N'Laboratory Manager; Doctors & Medical Staff',
    t.Period_Start, N'Test Category | Priority', CONVERT(nvarchar(200), t.Test_Category + N' | ' + t.Priority),
    CAST((t.Turnaround_Minute_Sum / 60.0) / NULLIF(CAST(t.Order_Count AS decimal(19,4)),0) AS decimal(19,4)), N'Hours',
    CAST(t.Turnaround_Minute_Sum / 60.0 AS decimal(19,4)), CAST(t.Order_Count AS decimal(19,4)),
    N'At order grain: first result timestamp minus order time, converted from minutes to hours, for completed orders with a result. Categories keep culture and AFP send-outs separate; canceled/no-result/negative-time orders are excluded.'
FROM TurnaroundStats AS t;
GO

CREATE OR ALTER VIEW dbo.vw_KPI_40_All
AS
    SELECT KPI_ID, KPI_Name, Use_Case_ID, Use_Case_Name, Primary_Actors,
           Period_Start, Dimension_Name, Dimension_Value, KPI_Value, Unit,
           Numerator, Denominator, Definition_Notes
    FROM dbo.vw_KPI_Executive
    UNION ALL
    SELECT KPI_ID, KPI_Name, Use_Case_ID, Use_Case_Name, Primary_Actors,
           Period_Start, Dimension_Name, Dimension_Value, KPI_Value, Unit,
           Numerator, Denominator, Definition_Notes
    FROM dbo.vw_KPI_Geographic
    UNION ALL
    SELECT KPI_ID, KPI_Name, Use_Case_ID, Use_Case_Name, Primary_Actors,
           Period_Start, Dimension_Name, Dimension_Value, KPI_Value, Unit,
           Numerator, Denominator, Definition_Notes
    FROM dbo.vw_KPI_OperationsAdmissions
    UNION ALL
    SELECT KPI_ID, KPI_Name, Use_Case_ID, Use_Case_Name, Primary_Actors,
           Period_Start, Dimension_Name, Dimension_Value, KPI_Value, Unit,
           Numerator, Denominator, Definition_Notes
    FROM dbo.vw_KPI_TreatmentFollowUp
    UNION ALL
    SELECT KPI_ID, KPI_Name, Use_Case_ID, Use_Case_Name, Primary_Actors,
           Period_Start, Dimension_Name, Dimension_Value, KPI_Value, Unit,
           Numerator, Denominator, Definition_Notes
    FROM dbo.vw_KPI_Financial
    UNION ALL
    SELECT KPI_ID, KPI_Name, Use_Case_ID, Use_Case_Name, Primary_Actors,
           Period_Start, Dimension_Name, Dimension_Value, KPI_Value, Unit,
           Numerator, Denominator, Definition_Notes
    FROM dbo.vw_KPI_PatientFlow
    UNION ALL
    SELECT KPI_ID, KPI_Name, Use_Case_ID, Use_Case_Name, Primary_Actors,
           Period_Start, Dimension_Name, Dimension_Value, KPI_Value, Unit,
           Numerator, Denominator, Definition_Notes
    FROM dbo.vw_KPI_Laboratory;
GO
