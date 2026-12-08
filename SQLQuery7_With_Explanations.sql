USE Healthcare_Analytics;

GO

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب المتوسطات من جدول Visits.
SELECT
    COUNT(*) AS Total_Visits,
    COUNT(Wait_Time_Minutes) AS Visits_With_Wait_Time,
    COUNT(*) - COUNT(Wait_Time_Minutes) AS Missing_Wait_Time,
    MIN(Wait_Time_Minutes) AS Min_Wait_Time,
    MAX(Wait_Time_Minutes) AS Max_Wait_Time,
    AVG(CAST(Wait_Time_Minutes AS FLOAT)) AS Avg_Wait_Time
FROM dbo.Visits;

-- الهدف: حساب المتوسطات واستخراج أقل وأعلى القيم من جدول Visits.
SELECT
    d.Department_Name,
    COUNT(*) AS Total_Visits,
    AVG(CAST(v.Wait_Time_Minutes AS FLOAT)) AS Avg_Wait_Minutes,
    MIN(v.Wait_Time_Minutes) AS Min_Wait_Minutes,
    MAX(v.Wait_Time_Minutes) AS Max_Wait_Minutes,
    SUM(CASE WHEN v.Wait_Time_Minutes > 60 THEN 1 ELSE 0 END) AS Visits_Over_60_Min
FROM dbo.Visits v
LEFT JOIN dbo.Departments d
    ON v.Department_ID = d.Department_ID
GROUP BY d.Department_Name
ORDER BY Avg_Wait_Minutes DESC;

-- الهدف: حساب المتوسطات وحساب النسب المئوية والتوزيع من جدول Visits.
SELECT
    d.Department_Name,
    COUNT(*) AS Total_Visits,

    SUM(CASE
        WHEN v.Wait_Time_Minutes > 60 THEN 1
        ELSE 0
    END) AS Visits_Over_60_Min,

    CAST(
        SUM(CASE
            WHEN v.Wait_Time_Minutes > 60 THEN 1.0
            ELSE 0
        END) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Pct_Visits_Over_60_Min,

    CAST(
        AVG(CAST(v.Wait_Time_Minutes AS FLOAT))
        AS DECIMAL(10,2)
    ) AS Avg_Wait_Minutes

FROM dbo.Visits v
INNER JOIN dbo.Departments d
    ON v.Department_ID = d.Department_ID

GROUP BY
    d.Department_Name

ORDER BY
    Pct_Visits_Over_60_Min DESC;

    -- الهدف: حساب المتوسطات وحساب النسب المئوية والتوزيع من جدول Visits.
SELECT
    Visit_Type,
    COUNT(*) AS Total_Visits,
    CAST(AVG(CAST(Wait_Time_Minutes AS FLOAT)) AS DECIMAL(10,2))
        AS Avg_Wait_Minutes,

    SUM(CASE
        WHEN Wait_Time_Minutes > 60 THEN 1
        ELSE 0
    END) AS Visits_Over_60_Min,

    CAST(
        SUM(CASE WHEN Wait_Time_Minutes > 60 THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Pct_Over_60_Min

FROM dbo.Visits
GROUP BY Visit_Type
ORDER BY Avg_Wait_Minutes DESC;

-- الهدف: حساب المتوسطات وحساب النسب المئوية والتوزيع من جدول Visits.
SELECT
    Visit_Status,
    COUNT(*) AS Total_Visits,

    CAST(
        AVG(CAST(Wait_Time_Minutes AS FLOAT))
        AS DECIMAL(10,2)
    ) AS Avg_Wait_Minutes,

    SUM(CASE
        WHEN Wait_Time_Minutes > 60 THEN 1
        ELSE 0
    END) AS Visits_Over_60_Min,

    CAST(
        SUM(CASE
            WHEN Wait_Time_Minutes > 60 THEN 1.0
            ELSE 0
        END) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Pct_Over_60_Min

FROM dbo.Visits
GROUP BY Visit_Status
ORDER BY Avg_Wait_Minutes DESC;

USE Healthcare_Analytics;

GO

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب القيم أو الكيانات الفريدة من جدول Appointments.
SELECT
    COUNT(*) AS Total_Appointments,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    MIN(TRY_CONVERT(datetime2, Appointment_DateTime)) AS First_Appointment,
    MAX(TRY_CONVERT(datetime2, Appointment_DateTime)) AS Last_Appointment,
    COUNT(CASE WHEN Appointment_DateTime IS NULL THEN 1 END) AS Missing_Appointment_Date,
    COUNT(CASE WHEN Booking_Date IS NULL THEN 1 END) AS Missing_Booking_Date
FROM dbo.Appointments;

-- الهدف: حساب النسب المئوية والتوزيع وحساب الأعداد والإجماليات من جدول Appointments.
SELECT
    Appointment_Status,
    COUNT(*) AS Total_Appointments,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.Appointments
GROUP BY Appointment_Status
ORDER BY Total_Appointments DESC;

-- الهدف: حساب النسب المئوية والتوزيع وحساب القيم أو الكيانات الفريدة من جدول Appointments.
SELECT
    Appointment_Type,
    COUNT(*) AS Total_Appointments,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.Appointments
GROUP BY Appointment_Type
ORDER BY Total_Appointments DESC;

-- الهدف: حساب الأعداد والإجماليات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Appointments.
SELECT
    YEAR(TRY_CONVERT(datetime2, Appointment_DateTime)) AS Appointment_Year,
    MONTH(TRY_CONVERT(datetime2, Appointment_DateTime)) AS Appointment_Month,
    COUNT(*) AS Total_Appointments,
    SUM(CASE
        WHEN UPPER(LTRIM(RTRIM(Appointment_Status))) = 'COMPLETED'
        THEN 1 ELSE 0
    END) AS Completed_Appointments,
    SUM(CASE
        WHEN UPPER(LTRIM(RTRIM(Appointment_Status))) = 'CANCELLED'
        THEN 1 ELSE 0
    END) AS Cancelled_Appointments,
    SUM(CASE
        WHEN UPPER(LTRIM(RTRIM(Appointment_Status))) = 'NO-SHOW'
        THEN 1 ELSE 0
    END) AS No_Show_Appointments
FROM dbo.Appointments
WHERE TRY_CONVERT(datetime2, Appointment_DateTime) IS NOT NULL
GROUP BY
    YEAR(TRY_CONVERT(datetime2, Appointment_DateTime)),
    MONTH(TRY_CONVERT(datetime2, Appointment_DateTime))
ORDER BY Appointment_Year, Appointment_Month;

-- الهدف: حساب المتوسطات وحساب الأعداد والإجماليات من جدول Appointments.
SELECT
    Appointment_Type,
    COUNT(*) AS Total_Appointments,
    COUNT(CASE
        WHEN Booking_Date IS NOT NULL
         AND Appointment_DateTime IS NOT NULL
         AND TRY_CONVERT(datetime2, Booking_Date)
             <= TRY_CONVERT(datetime2, Appointment_DateTime)
        THEN 1
    END) AS Valid_Booking_Records,
    CAST(AVG(
        CASE
            WHEN Booking_Date IS NOT NULL
             AND Appointment_DateTime IS NOT NULL
             AND TRY_CONVERT(datetime2, Booking_Date)
                 <= TRY_CONVERT(datetime2, Appointment_DateTime)
            THEN DATEDIFF(
                DAY,
                TRY_CONVERT(datetime2, Booking_Date),
                TRY_CONVERT(datetime2, Appointment_DateTime)
            )
        END
    ) AS DECIMAL(10,2)) AS Avg_Booking_Lead_Days
FROM dbo.Appointments
GROUP BY Appointment_Type
ORDER BY Avg_Booking_Lead_Days DESC;

USE Healthcare_Analytics;

GO

-- الهدف: حساب القيم أو الكيانات الفريدة وحساب الأعداد والإجماليات من جدول Admissions.
SELECT
    COUNT(*) AS Total_Admissions,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(Admission_DateTime) AS Admissions_With_Date,
    COUNT(Discharge_DateTime) AS Admissions_With_Discharge,
    COUNT(CASE WHEN Discharge_DateTime IS NULL THEN 1 END) AS Admissions_Without_Discharge,
    MIN(TRY_CONVERT(datetime2, Admission_DateTime)) AS First_Admission,
    MAX(TRY_CONVERT(datetime2, Admission_DateTime)) AS Last_Admission
FROM dbo.Admissions;

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب المتوسطات من جدول Admissions.
SELECT
    COUNT(*) AS Total_Admissions,
    COUNT(Length_of_Stay_Days) AS Admissions_With_LOS,
    COUNT(CASE WHEN Length_of_Stay_Days IS NULL THEN 1 END) AS Missing_LOS,
    CAST(AVG(TRY_CONVERT(decimal(10,2), Length_of_Stay_Days)) AS DECIMAL(10,2)) AS Avg_LOS_Days,
    MIN(TRY_CONVERT(decimal(10,2), Length_of_Stay_Days)) AS Min_LOS_Days,
    MAX(TRY_CONVERT(decimal(10,2), Length_of_Stay_Days)) AS Max_LOS_Days,
    SUM(CASE WHEN TRY_CONVERT(decimal(10,2), Length_of_Stay_Days) > 7 THEN 1 ELSE 0 END) AS Admissions_Over_7_Days
FROM dbo.Admissions
WHERE TRY_CONVERT(decimal(10,2), Length_of_Stay_Days) >= 0;

-- الهدف: حساب المتوسطات وحساب القيم أو الكيانات الفريدة من جدول Admissions.
SELECT
    Admission_Type,
    COUNT(*) AS Total_Admissions,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    CAST(AVG(TRY_CONVERT(decimal(10,2), Length_of_Stay_Days)) AS DECIMAL(10,2)) AS Avg_LOS_Days
FROM dbo.Admissions
GROUP BY Admission_Type
ORDER BY Total_Admissions DESC;

-- الهدف: حساب القيم أو الكيانات الفريدة وحساب الأعداد والإجماليات من جدول Admissions.
SELECT
    YEAR(TRY_CONVERT(datetime2, Admission_DateTime)) AS Admission_Year,
    MONTH(TRY_CONVERT(datetime2, Admission_DateTime)) AS Admission_Month,
    COUNT(*) AS Total_Admissions,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients
FROM dbo.Admissions
WHERE TRY_CONVERT(datetime2, Admission_DateTime) IS NOT NULL
GROUP BY
    YEAR(TRY_CONVERT(datetime2, Admission_DateTime)),
    MONTH(TRY_CONVERT(datetime2, Admission_DateTime))
ORDER BY Admission_Year, Admission_Month;

-- الهدف: حساب المتوسطات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Admissions.
SELECT
    YEAR(TRY_CONVERT(datetime2, Discharge_DateTime)) AS Discharge_Year,
    MONTH(TRY_CONVERT(datetime2, Discharge_DateTime)) AS Discharge_Month,
    COUNT(*) AS Discharged_Admissions,
    CAST(AVG(TRY_CONVERT(decimal(10,2), Length_of_Stay_Days)) AS DECIMAL(10,2)) AS Avg_LOS_Days,
    SUM(CASE WHEN TRY_CONVERT(decimal(10,2), Length_of_Stay_Days) > 7 THEN 1 ELSE 0 END) AS Admissions_Over_7_Days,
    SUM(CASE WHEN TRY_CONVERT(decimal(10,2), Length_of_Stay_Days) = 0 THEN 1 ELSE 0 END) AS Same_Day_Admissions
FROM dbo.Admissions
WHERE Discharge_DateTime IS NOT NULL
  AND TRY_CONVERT(decimal(10,2), Length_of_Stay_Days) >= 0
GROUP BY
    YEAR(TRY_CONVERT(datetime2, Discharge_DateTime)),
    MONTH(TRY_CONVERT(datetime2, Discharge_DateTime))
ORDER BY Discharge_Year, Discharge_Month;

USE Healthcare_Analytics;

GO

-- الهدف: حساب القيم أو الكيانات الفريدة وحساب الأعداد والإجماليات من جدول Treatment_Outcomes.
SELECT
    COUNT(*) AS Total_Treatment_Records,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Visit_ID) AS Unique_Visits
FROM dbo.Treatment_Outcomes;

-- الهدف: حساب النسب المئوية والتوزيع وحساب الأعداد والإجماليات من جدول Treatment_Outcomes.
SELECT
    Outcome_Status,
    COUNT(*) AS Total_Records,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.Treatment_Outcomes
GROUP BY Outcome_Status
ORDER BY Total_Records DESC;

-- الهدف: حساب النسب المئوية والتوزيع وحساب الأعداد والإجماليات من جدول Treatment_Outcomes.
SELECT
    Follow_Up_Required,
    COUNT(*) AS Total_Records,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.Treatment_Outcomes
GROUP BY Follow_Up_Required
ORDER BY Total_Records DESC;

-- الهدف: حساب الأعداد والإجماليات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Treatment_Outcomes.
SELECT
    YEAR(TRY_CONVERT(date, Outcome_Date)) AS Outcome_Year,
    MONTH(TRY_CONVERT(date, Outcome_Date)) AS Outcome_Month,
    Outcome_Status,
    COUNT(*) AS Total_Records
FROM dbo.Treatment_Outcomes
WHERE TRY_CONVERT(date, Outcome_Date) IS NOT NULL
GROUP BY
    YEAR(TRY_CONVERT(date, Outcome_Date)),
    MONTH(TRY_CONVERT(date, Outcome_Date)),
    Outcome_Status
ORDER BY Outcome_Year, Outcome_Month, Total_Records DESC;

-- الهدف: حساب القيم أو الكيانات الفريدة وحساب الأعداد والإجماليات من جدول Treatment_Outcomes.
SELECT
    Outcome_Status,
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Visit_ID) AS Unique_Visits
FROM dbo.Treatment_Outcomes
GROUP BY Outcome_Status
ORDER BY Total_Records DESC;

-- الهدف: حساب القيم أو الكيانات الفريدة وحساب الأعداد والإجماليات من جدول Diagnoses.
SELECT
    COUNT(*) AS Total_Diagnoses,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Visit_ID) AS Unique_Visits,
    COUNT(DISTINCT Condition_Code) AS Unique_Conditions
FROM dbo.Diagnoses;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Diagnoses.
SELECT TOP 15
    Diagnosis_Name,
    COUNT(*) AS Diagnosis_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Visit_ID) AS Unique_Visits
FROM dbo.Diagnoses
GROUP BY Diagnosis_Name
ORDER BY Diagnosis_Count DESC;

-- الهدف: حساب النسب المئوية والتوزيع وحساب القيم أو الكيانات الفريدة من جدول Diagnoses.
SELECT
    Diagnosis_Category,
    COUNT(*) AS Diagnosis_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    CAST(
        COUNT(*) * 100.0 / NULLIF((SELECT COUNT(*) FROM dbo.Diagnoses), 0)
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.Diagnoses
GROUP BY Diagnosis_Category
ORDER BY Diagnosis_Count DESC;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Diagnoses.
SELECT
    YEAR(Onset_Date) AS Diagnosis_Year,
    MONTH(Onset_Date) AS Diagnosis_Month,
    COUNT(*) AS Diagnosis_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients
FROM dbo.Diagnoses
WHERE Onset_Date IS NOT NULL
GROUP BY
    YEAR(Onset_Date),
    MONTH(Onset_Date)
ORDER BY
    Diagnosis_Year,
    Diagnosis_Month;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Diagnoses.
SELECT
    Diagnosis_Status,
    Severity,
    Is_Primary,
    COUNT(*) AS Diagnosis_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients
FROM dbo.Diagnoses
GROUP BY
    Diagnosis_Status,
    Severity,
    Is_Primary
ORDER BY Diagnosis_Count DESC;

USE Healthcare_Analytics;

GO

-- الهدف: حساب القيم أو الكيانات الفريدة وحساب الأعداد والإجماليات من جدول Patient_History.
SELECT
    COUNT(*) AS Total_History_Records,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT History_Type) AS Unique_History_Types,
    COUNT(DISTINCT History_Item) AS Unique_History_Items
FROM dbo.Patient_History;

-- الهدف: حساب النسب المئوية والتوزيع وحساب القيم أو الكيانات الفريدة من جدول Patient_History.
SELECT
    History_Type,
    COUNT(*) AS History_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    CAST(
        COUNT(*) * 100.0 /
        NULLIF((SELECT COUNT(*) FROM dbo.Patient_History), 0)
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.Patient_History
GROUP BY History_Type
ORDER BY History_Count DESC;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Patient_History.
SELECT TOP 15
    History_Item,
    COUNT(*) AS Record_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients
FROM dbo.Patient_History
GROUP BY History_Item
ORDER BY Record_Count DESC;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Patient_History.
SELECT
    YEAR(Start_Date) AS History_Year,
    MONTH(Start_Date) AS History_Month,
    COUNT(*) AS History_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients
FROM dbo.Patient_History
WHERE Start_Date IS NOT NULL
GROUP BY
    YEAR(Start_Date),
    MONTH(Start_Date)
ORDER BY
    History_Year,
    History_Month;

-- الهدف: حساب المتوسطات وحساب القيم أو الكيانات الفريدة من جدول Patient_History.
SELECT
    Status,
    COUNT(*) AS Record_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    SUM(
        CASE WHEN End_Date IS NULL THEN 1 ELSE 0 END
    ) AS Records_Without_End_Date,
    AVG(
        CASE
            WHEN Start_Date IS NOT NULL AND End_Date IS NOT NULL
            THEN CAST(DATEDIFF(DAY, Start_Date, End_Date) AS DECIMAL(10,2))
        END
    ) AS Average_Duration_Days
FROM dbo.Patient_History
GROUP BY Status
ORDER BY Record_Count DESC;

USE Healthcare_Analytics;

GO

-- الهدف: حساب القيم أو الكيانات الفريدة وحساب الأعداد والإجماليات من جدول Symptoms.
SELECT
    COUNT(*) AS Total_Symptom_Records,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Visit_ID) AS Unique_Visits,
    COUNT(DISTINCT Symptom_Name) AS Unique_Symptoms
FROM dbo.Symptoms;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Symptoms.
SELECT TOP 15
    Symptom_Name,
    COUNT(*) AS Symptom_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Visit_ID) AS Unique_Visits
FROM dbo.Symptoms
GROUP BY Symptom_Name
ORDER BY Symptom_Count DESC;

-- الهدف: حساب النسب المئوية والتوزيع وحساب القيم أو الكيانات الفريدة من جدول Symptoms.
SELECT
    Severity,
    COUNT(*) AS Symptom_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    CAST(
        COUNT(*) * 100.0 /
        NULLIF((SELECT COUNT(*) FROM dbo.Symptoms), 0)
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.Symptoms
GROUP BY Severity
ORDER BY Symptom_Count DESC;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Symptoms.
SELECT
    YEAR(Reported_DateTime) AS Report_Year,
    MONTH(Reported_DateTime) AS Report_Month,
    COUNT(*) AS Symptom_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients
FROM dbo.Symptoms
WHERE Reported_DateTime IS NOT NULL
GROUP BY
    YEAR(Reported_DateTime),
    MONTH(Reported_DateTime)
ORDER BY
    Report_Year,
    Report_Month;

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب المتوسطات من جدول Symptoms.
SELECT TOP 15
    Symptom_Name,
    COUNT(*) AS Symptom_Count,
    AVG(CAST(Duration_Days AS DECIMAL(10,2))) AS Average_Duration_Days,
    MIN(Duration_Days) AS Minimum_Duration_Days,
    MAX(Duration_Days) AS Maximum_Duration_Days,
    COUNT(CASE WHEN Duration_Days IS NULL THEN 1 END) AS Missing_Duration_Records
FROM dbo.Symptoms
GROUP BY Symptom_Name
ORDER BY Symptom_Count DESC;

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب المتوسطات من جدول Symptoms.
SELECT
    Severity,
    COUNT(*) AS Symptom_Count,
    AVG(CAST(Duration_Days AS DECIMAL(10,2))) AS Average_Duration_Days,
    MIN(Duration_Days) AS Minimum_Duration_Days,
    MAX(Duration_Days) AS Maximum_Duration_Days,
    COUNT(CASE WHEN Duration_Days IS NULL THEN 1 END) AS Missing_Duration_Records
FROM dbo.Symptoms
GROUP BY Severity
ORDER BY Symptom_Count DESC;

USE Healthcare_Analytics;

GO

-- الهدف: حساب القيم أو الكيانات الفريدة وحساب الأعداد والإجماليات من جدول Medications.
SELECT
    COUNT(*) AS Total_Medication_Records,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Visit_ID) AS Unique_Visits,
    COUNT(DISTINCT Medication_Name) AS Unique_Medications,
    COUNT(DISTINCT Medication_Class) AS Unique_Medication_Classes
FROM dbo.Medications;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Medications.
SELECT TOP 15
    Medication_Name,
    Medication_Class,
    COUNT(*) AS Prescription_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Visit_ID) AS Unique_Visits
FROM dbo.Medications
GROUP BY
    Medication_Name,
    Medication_Class
ORDER BY Prescription_Count DESC;

-- الهدف: حساب النسب المئوية والتوزيع وحساب القيم أو الكيانات الفريدة من جدول Medications.
SELECT
    Medication_Class,
    COUNT(*) AS Prescription_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    CAST(
        COUNT(*) * 100.0 /
        NULLIF((SELECT COUNT(*) FROM dbo.Medications), 0)
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.Medications
GROUP BY Medication_Class
ORDER BY Prescription_Count DESC;

-- الهدف: حساب النسب المئوية والتوزيع وحساب القيم أو الكيانات الفريدة من جدول Medications.
SELECT
    Prescription_Status,
    COUNT(*) AS Prescription_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Visit_ID) AS Unique_Visits,
    CAST(
        COUNT(*) * 100.0 /
        NULLIF((SELECT COUNT(*) FROM dbo.Medications), 0)
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.Medications
GROUP BY Prescription_Status
ORDER BY Prescription_Count DESC;

-- الهدف: حساب المتوسطات وحساب الأعداد والإجماليات من جدول Medications.
SELECT
    Medication_Class,
    COUNT(*) AS Prescription_Count,
    SUM(Estimated_Cost_EGP) AS Total_Estimated_Cost_EGP,
    AVG(Estimated_Cost_EGP) AS Average_Cost_Per_Prescription,
    MIN(Estimated_Cost_EGP) AS Minimum_Cost,
    MAX(Estimated_Cost_EGP) AS Maximum_Cost
FROM dbo.Medications
GROUP BY Medication_Class
ORDER BY Total_Estimated_Cost_EGP DESC;

-- الهدف: حساب المتوسطات وحساب الأعداد والإجماليات من جدول Medications.
SELECT TOP 15
    Medication_Name,
    Medication_Class,
    COUNT(*) AS Prescription_Count,
    SUM(Estimated_Cost_EGP) AS Total_Estimated_Cost_EGP,
    AVG(Estimated_Cost_EGP) AS Average_Cost_Per_Prescription
FROM dbo.Medications
GROUP BY
    Medication_Name,
    Medication_Class
ORDER BY Total_Estimated_Cost_EGP DESC;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Medications.
SELECT
    YEAR(Start_Date) AS Prescription_Year,
    MONTH(Start_Date) AS Prescription_Month,
    COUNT(*) AS Prescription_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    SUM(Estimated_Cost_EGP) AS Monthly_Estimated_Cost_EGP
FROM dbo.Medications
WHERE Start_Date IS NOT NULL
GROUP BY
    YEAR(Start_Date),
    MONTH(Start_Date)
ORDER BY
    Prescription_Year,
    Prescription_Month;

-- الهدف: حساب المتوسطات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Medications.
SELECT
    Medication_Class,
    COUNT(*) AS Prescription_Count,
    AVG(
        CASE
            WHEN Start_Date IS NOT NULL AND End_Date IS NOT NULL
                 AND End_Date >= Start_Date
            THEN CAST(DATEDIFF(DAY, Start_Date, End_Date) AS DECIMAL(10,2))
        END
    ) AS Average_Duration_Days,
    MIN(
        CASE
            WHEN End_Date >= Start_Date
            THEN DATEDIFF(DAY, Start_Date, End_Date)
        END
    ) AS Minimum_Duration_Days,
    MAX(
        CASE
            WHEN End_Date >= Start_Date
            THEN DATEDIFF(DAY, Start_Date, End_Date)
        END
    ) AS Maximum_Duration_Days,
    SUM(CASE WHEN End_Date IS NULL THEN 1 ELSE 0 END) AS Records_Without_End_Date
FROM dbo.Medications
GROUP BY Medication_Class
ORDER BY Prescription_Count DESC;

-- الهدف: حساب القيم أو الكيانات الفريدة وحساب الأعداد والإجماليات من جدول Medications.
SELECT
    Route,
    COUNT(*) AS Prescription_Count,
    COUNT(DISTINCT Medication_Name) AS Unique_Medications,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    SUM(Estimated_Cost_EGP) AS Total_Estimated_Cost_EGP
FROM dbo.Medications
GROUP BY Route
ORDER BY Prescription_Count DESC;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Medications.
SELECT
    Frequency,
    COUNT(*) AS Prescription_Count,
    COUNT(DISTINCT Medication_Name) AS Unique_Medications,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients
FROM dbo.Medications
GROUP BY Frequency
ORDER BY Prescription_Count DESC;

-- الهدف: حساب القيم أو الكيانات الفريدة وحساب الأعداد والإجماليات من جدول Medications.
SELECT
    Prescribed_By_Doctor_ID,
    COUNT(*) AS Prescription_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Medication_Name) AS Unique_Medications,
    SUM(Estimated_Cost_EGP) AS Total_Estimated_Cost_EGP
FROM dbo.Medications
GROUP BY Prescribed_By_Doctor_ID
ORDER BY Prescription_Count DESC;

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب الأعداد والإجماليات من جدول Medications.
SELECT
    COUNT(*) AS Total_Records,
    SUM(CASE WHEN Medication_Name IS NULL THEN 1 ELSE 0 END) AS Missing_Medication_Name,
    SUM(CASE WHEN Medication_Class IS NULL THEN 1 ELSE 0 END) AS Missing_Medication_Class,
    SUM(CASE WHEN Estimated_Cost_EGP IS NULL THEN 1 ELSE 0 END) AS Missing_Cost,
    SUM(CASE WHEN Estimated_Cost_EGP < 0 THEN 1 ELSE 0 END) AS Negative_Cost_Records,
    SUM(CASE WHEN Start_Date IS NULL THEN 1 ELSE 0 END) AS Missing_Start_Date,
    SUM(CASE WHEN End_Date < Start_Date THEN 1 ELSE 0 END) AS Invalid_Date_Ranges,
    SUM(CASE WHEN End_Date IS NULL THEN 1 ELSE 0 END) AS Missing_End_Date
FROM dbo.Medications;

USE Healthcare_Analytics;

GO

-- الهدف: حساب القيم أو الكيانات الفريدة وحساب الأعداد والإجماليات من جدول Lab_Orders.
SELECT
    COUNT(*) AS Total_Lab_Orders,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Visit_ID) AS Unique_Visits,
    COUNT(DISTINCT Test_ID) AS Unique_Tests,
    COUNT(DISTINCT Lab_ID) AS Unique_Labs
FROM dbo.Lab_Orders;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Lab_Orders.
SELECT
    Test_ID,
    COUNT(*) AS Order_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Visit_ID) AS Unique_Visits
FROM dbo.Lab_Orders
GROUP BY Test_ID
ORDER BY Order_Count DESC;

-- الهدف: حساب النسب المئوية والتوزيع وحساب القيم أو الكيانات الفريدة من جدول Lab_Orders.
SELECT
    Priority,
    COUNT(*) AS Order_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    CAST(
        COUNT(*) * 100.0 /
        NULLIF((SELECT COUNT(*) FROM dbo.Lab_Orders), 0)
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.Lab_Orders
GROUP BY Priority
ORDER BY Order_Count DESC;

-- الهدف: حساب النسب المئوية والتوزيع وحساب القيم أو الكيانات الفريدة من جدول Lab_Orders.
SELECT
    Order_Status,
    COUNT(*) AS Order_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Visit_ID) AS Unique_Visits,
    CAST(
        COUNT(*) * 100.0 /
        NULLIF((SELECT COUNT(*) FROM dbo.Lab_Orders), 0)
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.Lab_Orders
GROUP BY Order_Status
ORDER BY Order_Count DESC;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Lab_Orders.
SELECT
    YEAR(Ordered_DateTime) AS Order_Year,
    MONTH(Ordered_DateTime) AS Order_Month,
    COUNT(*) AS Order_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Visit_ID) AS Unique_Visits
FROM dbo.Lab_Orders
WHERE Ordered_DateTime IS NOT NULL
GROUP BY
    YEAR(Ordered_DateTime),
    MONTH(Ordered_DateTime)
ORDER BY
    Order_Year,
    Order_Month;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Lab_Orders.
SELECT
    Lab_ID,
    COUNT(*) AS Order_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Test_ID) AS Unique_Tests
FROM dbo.Lab_Orders
GROUP BY Lab_ID
ORDER BY Order_Count DESC;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Lab_Orders.
SELECT
    Ordering_Doctor_ID,
    COUNT(*) AS Order_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Test_ID) AS Unique_Tests
FROM dbo.Lab_Orders
GROUP BY Ordering_Doctor_ID
ORDER BY Order_Count DESC;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Lab_Orders.
SELECT
    Priority,
    Order_Status,
    COUNT(*) AS Order_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients
FROM dbo.Lab_Orders
GROUP BY
    Priority,
    Order_Status
ORDER BY
    Priority,
    Order_Count DESC;

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب الأعداد والإجماليات من جدول Lab_Orders.
SELECT
    COUNT(*) AS Total_Records,
    SUM(CASE WHEN Patient_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Patient_ID,
    SUM(CASE WHEN Visit_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Visit_ID,
    SUM(CASE WHEN Test_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Test_ID,
    SUM(CASE WHEN Ordered_DateTime IS NULL THEN 1 ELSE 0 END) AS Missing_Order_Date,
    SUM(CASE WHEN Ordering_Doctor_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Doctor_ID,
    SUM(CASE WHEN Lab_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Lab_ID,
    SUM(CASE WHEN Priority IS NULL THEN 1 ELSE 0 END) AS Missing_Priority,
    SUM(CASE WHEN Order_Status IS NULL THEN 1 ELSE 0 END) AS Missing_Order_Status
FROM dbo.Lab_Orders;

USE Healthcare_Analytics;

GO

-- الهدف: حساب القيم أو الكيانات الفريدة وحساب الأعداد والإجماليات من جدول Lab_Results.
SELECT
    COUNT(*) AS Total_Lab_Results,
    COUNT(DISTINCT Lab_Order_ID) AS Unique_Lab_Orders,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Analyte_Name) AS Unique_Analytes,
    COUNT(DISTINCT Result_Unit) AS Unique_Result_Units,
    COUNT(Result_Value) AS Results_With_Values,
    COUNT(*) - COUNT(Result_Value) AS Results_Without_Values
FROM Lab_Results;

-- الهدف: حساب المتوسطات وحساب القيم أو الكيانات الفريدة من جدول Lab_Results.
SELECT
    Analyte_Name,
    COUNT(*) AS Result_Count,
    COUNT(DISTINCT Lab_Order_ID) AS Unique_Orders,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(Result_Value) AS Results_With_Values,
    AVG(Result_Value) AS Average_Result_Value,
    MIN(Result_Value) AS Minimum_Result_Value,
    MAX(Result_Value) AS Maximum_Result_Value
FROM Lab_Results
GROUP BY Analyte_Name
ORDER BY Result_Count DESC;

-- الهدف: حساب النسب المئوية والتوزيع وحساب القيم أو الكيانات الفريدة من جدول Lab_Results.
SELECT
    COALESCE(Abnormal_Flag, 'Not Specified') AS Abnormal_Flag,
    COUNT(*) AS Result_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Lab_Order_ID) AS Unique_Orders,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM Lab_Results
GROUP BY Abnormal_Flag
ORDER BY Result_Count DESC;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Lab_Results.
SELECT
    YEAR(Result_DateTime) AS Result_Year,
    MONTH(Result_DateTime) AS Result_Month,
    COUNT(*) AS Result_Count,
    COUNT(DISTINCT Lab_Order_ID) AS Unique_Orders,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(Result_Value) AS Results_With_Values
FROM Lab_Results
GROUP BY
    YEAR(Result_DateTime),
    MONTH(Result_DateTime)
ORDER BY
    Result_Year,
    Result_Month;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Lab_Results.
SELECT
    Analyte_Name,
    COALESCE(Abnormal_Flag, 'Not Specified') AS Abnormal_Flag,
    COUNT(*) AS Result_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients
FROM Lab_Results
GROUP BY
    Analyte_Name,
    Abnormal_Flag
ORDER BY
    Analyte_Name,
    Result_Count DESC;

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب الأعداد والإجماليات من جدول Lab_Results.
SELECT
    Analyte_Name,
    COUNT(*) AS Total_Results,
    SUM(CASE
        WHEN Result_Value IS NOT NULL
         AND Reference_Range_Low IS NOT NULL
         AND Reference_Range_High IS NOT NULL
         AND Result_Value < Reference_Range_Low
        THEN 1 ELSE 0
    END) AS Below_Reference_Range,
    SUM(CASE
        WHEN Result_Value IS NOT NULL
         AND Reference_Range_Low IS NOT NULL
         AND Reference_Range_High IS NOT NULL
         AND Result_Value BETWEEN Reference_Range_Low AND Reference_Range_High
        THEN 1 ELSE 0
    END) AS Within_Reference_Range,
    SUM(CASE
        WHEN Result_Value IS NOT NULL
         AND Reference_Range_Low IS NOT NULL
         AND Reference_Range_High IS NOT NULL
         AND Result_Value > Reference_Range_High
        THEN 1 ELSE 0
    END) AS Above_Reference_Range,
    SUM(CASE
        WHEN Result_Value IS NULL
          OR Reference_Range_Low IS NULL
          OR Reference_Range_High IS NULL
        THEN 1 ELSE 0
    END) AS Missing_Comparison_Data
FROM Lab_Results
GROUP BY Analyte_Name
ORDER BY Total_Results DESC;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Lab_Results.
SELECT
    Analyte_Name,
    COALESCE(Result_Unit, 'Not Specified') AS Result_Unit,
    COUNT(*) AS Result_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients
FROM Lab_Results
GROUP BY
    Analyte_Name,
    Result_Unit
ORDER BY
    Analyte_Name,
    Result_Count DESC;

-- الهدف: حساب المتوسطات من جدول First_Result_Per_Order.
WITH First_Result_Per_Order AS (
    SELECT
        Lab_Order_ID,
        MIN(Result_DateTime) AS First_Result_DateTime
    FROM Lab_Results
    GROUP BY Lab_Order_ID
)
SELECT
    COUNT(*) AS Orders_With_Results,
    AVG(CAST(
        DATEDIFF(MINUTE, LO.Ordered_DateTime, FR.First_Result_DateTime)
        AS FLOAT
    )) AS Average_TAT_Minutes,
    MIN(DATEDIFF(
        MINUTE, LO.Ordered_DateTime, FR.First_Result_DateTime
    )) AS Minimum_TAT_Minutes,
    MAX(DATEDIFF(
        MINUTE, LO.Ordered_DateTime, FR.First_Result_DateTime
    )) AS Maximum_TAT_Minutes,
    SUM(CASE
        WHEN FR.First_Result_DateTime < LO.Ordered_DateTime
        THEN 1 ELSE 0
    END) AS Negative_TAT_Orders
FROM First_Result_Per_Order FR
INNER JOIN Lab_Orders LO
    ON FR.Lab_Order_ID = LO.Lab_Order_ID;

-- الهدف: حساب المتوسطات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول First_Result_Per_Order.
WITH First_Result_Per_Order AS (
    SELECT
        Lab_Order_ID,
        MIN(Result_DateTime) AS First_Result_DateTime
    FROM Lab_Results
    GROUP BY Lab_Order_ID
)
SELECT
    LO.Priority,
    COUNT(*) AS Orders_With_Results,
    AVG(CAST(
        DATEDIFF(MINUTE, LO.Ordered_DateTime, FR.First_Result_DateTime)
        AS FLOAT
    )) AS Average_TAT_Minutes,
    MIN(DATEDIFF(
        MINUTE, LO.Ordered_DateTime, FR.First_Result_DateTime
    )) AS Minimum_TAT_Minutes,
    MAX(DATEDIFF(
        MINUTE, LO.Ordered_DateTime, FR.First_Result_DateTime
    )) AS Maximum_TAT_Minutes
FROM First_Result_Per_Order FR
INNER JOIN Lab_Orders LO
    ON FR.Lab_Order_ID = LO.Lab_Order_ID
GROUP BY LO.Priority
ORDER BY Average_TAT_Minutes;

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب الأعداد والإجماليات من جدول Lab_Results.
SELECT
    COUNT(*) AS Total_Records,
    SUM(CASE WHEN Lab_Result_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Lab_Result_ID,
    SUM(CASE WHEN Lab_Order_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Lab_Order_ID,
    SUM(CASE WHEN Patient_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Patient_ID,
    SUM(CASE WHEN Analyte_Name IS NULL THEN 1 ELSE 0 END) AS Missing_Analyte_Name,
    SUM(CASE WHEN Result_DateTime IS NULL THEN 1 ELSE 0 END) AS Missing_Result_DateTime,
    SUM(CASE WHEN Result_Value IS NULL THEN 1 ELSE 0 END) AS Missing_Result_Value,
    SUM(CASE WHEN Result_Unit IS NULL THEN 1 ELSE 0 END) AS Missing_Result_Unit,
    SUM(CASE WHEN Reference_Range_Low IS NULL THEN 1 ELSE 0 END) AS Missing_Reference_Low,
    SUM(CASE WHEN Reference_Range_High IS NULL THEN 1 ELSE 0 END) AS Missing_Reference_High,
    SUM(CASE WHEN Abnormal_Flag IS NULL THEN 1 ELSE 0 END) AS Missing_Abnormal_Flag,
    COUNT(*) - COUNT(DISTINCT Lab_Result_ID) AS Duplicate_Result_IDs
FROM Lab_Results;

-- الهدف: حساب الأعداد والإجماليات من جدول Lab_Results.
SELECT
    COUNT(*) AS Total_Result_Records,
    SUM(CASE
        WHEN LO.Lab_Order_ID IS NULL THEN 1 ELSE 0
    END) AS Results_Without_Matching_Order,
    SUM(CASE
        WHEN LO.Lab_Order_ID IS NOT NULL
         AND LR.Patient_ID <> LO.Patient_ID
        THEN 1 ELSE 0
    END) AS Patient_ID_Mismatches
FROM Lab_Results LR
LEFT JOIN Lab_Orders LO
    ON LR.Lab_Order_ID = LO.Lab_Order_ID;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Results_Per_Order.
WITH Results_Per_Order AS (
    SELECT
        Lab_Order_ID,
        COUNT(*) AS Result_Count
    FROM Lab_Results
    GROUP BY Lab_Order_ID
)
SELECT
    Result_Count,
    COUNT(*) AS Number_Of_Orders
FROM Results_Per_Order
GROUP BY Result_Count
ORDER BY Result_Count;

USE Healthcare_Analytics;

GO

-- الهدف: حساب المتوسطات وحساب القيم أو الكيانات الفريدة من جدول Procedures.
SELECT
    COUNT(*) AS Total_Procedures,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Visit_ID) AS Unique_Visits,
    COUNT(DISTINCT Procedure_Name) AS Unique_Procedure_Names,
    COUNT(DISTINCT Procedure_Category) AS Unique_Categories,
    COUNT(DISTINCT Hospital_ID) AS Unique_Hospitals,
    COUNT(DISTINCT Doctor_ID) AS Unique_Doctors,
    SUM(Procedure_Cost_EGP) AS Total_Procedure_Cost_EGP,
    AVG(Procedure_Cost_EGP) AS Average_Procedure_Cost_EGP
FROM Procedures;

-- الهدف: حساب المتوسطات وحساب القيم أو الكيانات الفريدة من جدول Procedures.
SELECT
    Procedure_Name,
    COUNT(*) AS Procedure_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Visit_ID) AS Unique_Visits,
    AVG(Procedure_Cost_EGP) AS Average_Cost_EGP,
    SUM(Procedure_Cost_EGP) AS Total_Cost_EGP
FROM Procedures
GROUP BY Procedure_Name
ORDER BY Procedure_Count DESC;

-- الهدف: حساب المتوسطات وحساب النسب المئوية والتوزيع من جدول Procedures.
SELECT
    Procedure_Category,
    COUNT(*) AS Procedure_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    AVG(Procedure_Cost_EGP) AS Average_Cost_EGP,
    SUM(Procedure_Cost_EGP) AS Total_Cost_EGP,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM Procedures
GROUP BY Procedure_Category
ORDER BY Procedure_Count DESC;

-- الهدف: حساب المتوسطات وحساب النسب المئوية والتوزيع من جدول Procedures.
SELECT
    Procedure_Status,
    COUNT(*) AS Procedure_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    AVG(Procedure_Cost_EGP) AS Average_Cost_EGP,
    SUM(Procedure_Cost_EGP) AS Total_Cost_EGP,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM Procedures
GROUP BY Procedure_Status
ORDER BY Procedure_Count DESC;

-- الهدف: حساب المتوسطات وحساب القيم أو الكيانات الفريدة من جدول Procedures.
SELECT
    YEAR(Procedure_Date) AS Procedure_Year,
    MONTH(Procedure_Date) AS Procedure_Month,
    COUNT(*) AS Procedure_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Visit_ID) AS Unique_Visits,
    SUM(Procedure_Cost_EGP) AS Total_Cost_EGP,
    AVG(Procedure_Cost_EGP) AS Average_Cost_EGP
FROM Procedures
GROUP BY
    YEAR(Procedure_Date),
    MONTH(Procedure_Date)
ORDER BY
    Procedure_Year,
    Procedure_Month;

-- الهدف: حساب المتوسطات وحساب القيم أو الكيانات الفريدة من جدول Procedures.
SELECT
    Hospital_ID,
    COUNT(*) AS Procedure_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Doctor_ID) AS Unique_Doctors,
    SUM(Procedure_Cost_EGP) AS Total_Cost_EGP,
    AVG(Procedure_Cost_EGP) AS Average_Cost_EGP
FROM Procedures
GROUP BY Hospital_ID
ORDER BY Procedure_Count DESC;

-- الهدف: حساب المتوسطات وحساب القيم أو الكيانات الفريدة من جدول Procedures.
SELECT
    Doctor_ID,
    COUNT(*) AS Procedure_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Hospital_ID) AS Hospitals_Worked_In,
    SUM(Procedure_Cost_EGP) AS Total_Cost_EGP,
    AVG(Procedure_Cost_EGP) AS Average_Cost_EGP
FROM Procedures
GROUP BY Doctor_ID
ORDER BY Procedure_Count DESC;

-- الهدف: حساب المتوسطات وحساب الأعداد والإجماليات من جدول Procedures.
SELECT
    Procedure_Category,
    Procedure_Status,
    COUNT(*) AS Procedure_Count,
    SUM(Procedure_Cost_EGP) AS Total_Cost_EGP,
    AVG(Procedure_Cost_EGP) AS Average_Cost_EGP
FROM Procedures
GROUP BY
    Procedure_Category,
    Procedure_Status
ORDER BY
    Procedure_Category,
    Procedure_Count DESC;

-- الهدف: حساب المتوسطات وحساب الأعداد والإجماليات من جدول Procedures.
SELECT
    MIN(Procedure_Cost_EGP) AS Minimum_Cost_EGP,
    MAX(Procedure_Cost_EGP) AS Maximum_Cost_EGP,
    AVG(Procedure_Cost_EGP) AS Average_Cost_EGP,
    SUM(Procedure_Cost_EGP) AS Total_Cost_EGP,
    STDEV(Procedure_Cost_EGP) AS Cost_Standard_Deviation,
    SUM(CASE WHEN Procedure_Cost_EGP = 0 THEN 1 ELSE 0 END) AS Zero_Cost_Procedures,
    SUM(CASE WHEN Procedure_Cost_EGP < 0 THEN 1 ELSE 0 END) AS Negative_Cost_Procedures
FROM Procedures;

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب الأعداد والإجماليات من جدول Procedures.
SELECT
    COUNT(*) AS Total_Records,
    SUM(CASE WHEN Procedure_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Procedure_ID,
    SUM(CASE WHEN Patient_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Patient_ID,
    SUM(CASE WHEN Visit_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Visit_ID,
    SUM(CASE WHEN Procedure_Name IS NULL THEN 1 ELSE 0 END) AS Missing_Procedure_Name,
    SUM(CASE WHEN Procedure_Category IS NULL THEN 1 ELSE 0 END) AS Missing_Category,
    SUM(CASE WHEN Procedure_Date IS NULL THEN 1 ELSE 0 END) AS Missing_Procedure_Date,
    SUM(CASE WHEN Hospital_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Hospital_ID,
    SUM(CASE WHEN Doctor_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Doctor_ID,
    SUM(CASE WHEN Procedure_Status IS NULL THEN 1 ELSE 0 END) AS Missing_Procedure_Status,
    SUM(CASE WHEN Procedure_Cost_EGP IS NULL THEN 1 ELSE 0 END) AS Missing_Cost,
    COUNT(*) - COUNT(DISTINCT Procedure_ID) AS Duplicate_Procedure_IDs
FROM Procedures;

-- الهدف: حساب الأعداد والإجماليات من جدول Procedures.
SELECT
    COUNT(*) AS Total_Procedure_Records,

    SUM(CASE
        WHEN V.Visit_ID IS NULL THEN 1 ELSE 0
    END) AS Procedures_Without_Matching_Visit,

    SUM(CASE
        WHEN V.Visit_ID IS NOT NULL
         AND P.Patient_ID <> V.Patient_ID
        THEN 1 ELSE 0
    END) AS Patient_ID_Mismatches,

    SUM(CASE
        WHEN H.Hospital_ID IS NULL THEN 1 ELSE 0
    END) AS Procedures_Without_Matching_Hospital,

    SUM(CASE
        WHEN D.Doctor_ID IS NULL THEN 1 ELSE 0
    END) AS Procedures_Without_Matching_Doctor

FROM Procedures PR

LEFT JOIN Visits V
    ON PR.Visit_ID = V.Visit_ID

LEFT JOIN Patients P
    ON PR.Patient_ID = P.Patient_ID

LEFT JOIN Hospitals H
    ON PR.Hospital_ID = H.Hospital_ID

LEFT JOIN Doctors D
    ON PR.Doctor_ID = D.Doctor_ID;

USE Healthcare_Analytics;

GO

-- الهدف: حساب القيم أو الكيانات الفريدة وحساب الأعداد والإجماليات من جدول Vaccinations.
SELECT
    COUNT(*) AS Total_Vaccinations,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Vaccine_Name) AS Unique_Vaccines,
    COUNT(DISTINCT Hospital_ID) AS Unique_Hospitals,
    COUNT(DISTINCT Provider_ID) AS Unique_Providers,
    COUNT(DISTINCT Vaccination_ID) AS Unique_Vaccination_IDs,
    MIN(Vaccination_Date) AS First_Vaccination_Date,
    MAX(Vaccination_Date) AS Last_Vaccination_Date
FROM Vaccinations;

-- الهدف: حساب المتوسطات وحساب القيم أو الكيانات الفريدة من جدول Vaccinations.
SELECT
    Vaccine_Name,
    COUNT(*) AS Vaccination_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Hospital_ID) AS Unique_Hospitals,
    AVG(CAST(Dose_Number AS FLOAT)) AS Average_Dose_Number,
    MIN(Dose_Number) AS Minimum_Dose,
    MAX(Dose_Number) AS Maximum_Dose
FROM Vaccinations
GROUP BY Vaccine_Name
ORDER BY Vaccination_Count DESC;

-- الهدف: حساب النسب المئوية والتوزيع وحساب القيم أو الكيانات الفريدة من جدول Vaccinations.
SELECT
    Dose_Number,
    COUNT(*) AS Vaccination_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM Vaccinations
GROUP BY Dose_Number
ORDER BY Dose_Number;

-- الهدف: حساب النسب المئوية والتوزيع وحساب القيم أو الكيانات الفريدة من جدول Vaccinations.
SELECT
    Vaccination_Status,
    COUNT(*) AS Vaccination_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM Vaccinations
GROUP BY Vaccination_Status
ORDER BY Vaccination_Count DESC;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Vaccinations.
SELECT
    YEAR(Vaccination_Date) AS Vaccination_Year,
    MONTH(Vaccination_Date) AS Vaccination_Month,
    COUNT(*) AS Vaccination_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Vaccine_Name) AS Unique_Vaccines
FROM Vaccinations
GROUP BY
    YEAR(Vaccination_Date),
    MONTH(Vaccination_Date)
ORDER BY
    Vaccination_Year,
    Vaccination_Month;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Vaccinations.
SELECT
    Hospital_ID,
    COUNT(*) AS Vaccination_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Vaccine_Name) AS Unique_Vaccines,
    COUNT(DISTINCT Provider_ID) AS Unique_Providers
FROM Vaccinations
GROUP BY Hospital_ID
ORDER BY Vaccination_Count DESC;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Vaccinations.
SELECT
    Provider_ID,
    COUNT(*) AS Vaccination_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Vaccine_Name) AS Unique_Vaccines,
    COUNT(DISTINCT Hospital_ID) AS Hospitals_Worked_In
FROM Vaccinations
GROUP BY Provider_ID
ORDER BY Vaccination_Count DESC;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Vaccinations.
SELECT
    Vaccine_Name,
    Dose_Number,
    COUNT(*) AS Vaccination_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients
FROM Vaccinations
GROUP BY
    Vaccine_Name,
    Dose_Number
ORDER BY
    Vaccine_Name,
    Dose_Number;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Vaccinations.
SELECT
    Vaccine_Name,
    Vaccination_Status,
    COUNT(*) AS Vaccination_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients
FROM Vaccinations
GROUP BY
    Vaccine_Name,
    Vaccination_Status
ORDER BY
    Vaccine_Name,
    Vaccination_Count DESC;

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب الأعداد والإجماليات من جدول Vaccinations.
SELECT
    COUNT(*) AS Total_Records,
    SUM(CASE WHEN Vaccination_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Vaccination_ID,
    SUM(CASE WHEN Patient_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Patient_ID,
    SUM(CASE WHEN Vaccine_Name IS NULL THEN 1 ELSE 0 END) AS Missing_Vaccine_Name,
    SUM(CASE WHEN Dose_Number IS NULL THEN 1 ELSE 0 END) AS Missing_Dose_Number,
    SUM(CASE WHEN Vaccination_Date IS NULL THEN 1 ELSE 0 END) AS Missing_Vaccination_Date,
    SUM(CASE WHEN Hospital_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Hospital_ID,
    SUM(CASE WHEN Provider_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Provider_ID,
    SUM(CASE WHEN Vaccination_Status IS NULL THEN 1 ELSE 0 END) AS Missing_Vaccination_Status,
    COUNT(*) - COUNT(DISTINCT Vaccination_ID) AS Duplicate_Vaccination_IDs
FROM Vaccinations;

-- الهدف: حساب الأعداد والإجماليات من جدول Vaccinations.
SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE
        WHEN P.Patient_ID IS NULL THEN 1 ELSE 0
    END) AS Vaccinations_Without_Matching_Patient,

    SUM(CASE
        WHEN H.Hospital_ID IS NULL THEN 1 ELSE 0
    END) AS Vaccinations_Without_Matching_Hospital,

    SUM(CASE
        WHEN PR.Provider_ID IS NULL THEN 1 ELSE 0
    END) AS Vaccinations_Without_Matching_Provider

FROM Vaccinations V

LEFT JOIN Patients P
    ON V.Patient_ID = P.Patient_ID

LEFT JOIN Hospitals H
    ON V.Hospital_ID = H.Hospital_ID

LEFT JOIN Providers PR
    ON V.Provider_ID = PR.Provider_ID;

USE Healthcare_Analytics;

GO

-- الهدف: حساب المتوسطات وحساب القيم أو الكيانات الفريدة من جدول Payments.
SELECT
    COUNT(*) AS Total_Payments,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Visit_ID) AS Unique_Visits,
    COUNT(DISTINCT Payment_ID) AS Unique_Payment_IDs,
    SUM(Gross_Amount_EGP) AS Total_Gross_Amount_EGP,
    SUM(Insurance_Coverage_EGP) AS Total_Insurance_Coverage_EGP,
    SUM(Patient_Paid_EGP) AS Total_Patient_Paid_EGP,
    SUM(Outstanding_Balance_EGP) AS Total_Outstanding_Balance_EGP,
    AVG(Gross_Amount_EGP) AS Average_Gross_Amount_EGP,
    AVG(Patient_Paid_EGP) AS Average_Patient_Paid_EGP
FROM Payments;

-- الهدف: حساب المتوسطات وحساب النسب المئوية والتوزيع من جدول Payments.
SELECT
    Service_Type,
    COUNT(*) AS Payment_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    SUM(Gross_Amount_EGP) AS Total_Gross_EGP,
    SUM(Insurance_Coverage_EGP) AS Total_Insurance_EGP,
    SUM(Patient_Paid_EGP) AS Total_Patient_Paid_EGP,
    SUM(Outstanding_Balance_EGP) AS Total_Outstanding_EGP,
    AVG(Gross_Amount_EGP) AS Average_Gross_Amount_EGP,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM Payments
GROUP BY Service_Type
ORDER BY Total_Gross_EGP DESC;

-- الهدف: حساب النسب المئوية والتوزيع وحساب القيم أو الكيانات الفريدة من جدول Payments.
SELECT
    Payment_Status,
    COUNT(*) AS Payment_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    SUM(Gross_Amount_EGP) AS Total_Gross_EGP,
    SUM(Insurance_Coverage_EGP) AS Total_Insurance_EGP,
    SUM(Patient_Paid_EGP) AS Total_Patient_Paid_EGP,
    SUM(Outstanding_Balance_EGP) AS Total_Outstanding_EGP,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM Payments
GROUP BY Payment_Status
ORDER BY Payment_Count DESC;

-- الهدف: حساب المتوسطات وحساب النسب المئوية والتوزيع من جدول Payments.
SELECT
    Payment_Method,
    COUNT(*) AS Payment_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    SUM(Patient_Paid_EGP) AS Total_Patient_Paid_EGP,
    AVG(Patient_Paid_EGP) AS Average_Patient_Paid_EGP,
    SUM(Outstanding_Balance_EGP) AS Total_Outstanding_EGP,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM Payments
GROUP BY Payment_Method
ORDER BY Payment_Count DESC;

-- الهدف: حساب القيم أو الكيانات الفريدة وحساب الأعداد والإجماليات من جدول Payments.
SELECT
    YEAR(Service_Date) AS Payment_Year,
    MONTH(Service_Date) AS Payment_Month,
    COUNT(*) AS Payment_Count,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    SUM(Gross_Amount_EGP) AS Total_Gross_EGP,
    SUM(Insurance_Coverage_EGP) AS Total_Insurance_EGP,
    SUM(Patient_Paid_EGP) AS Total_Patient_Paid_EGP,
    SUM(Outstanding_Balance_EGP) AS Total_Outstanding_EGP
FROM Payments
GROUP BY
    YEAR(Service_Date),
    MONTH(Service_Date)
ORDER BY
    Payment_Year,
    Payment_Month;

-- الهدف: حساب الأعداد والإجماليات من جدول Payments.
SELECT
    SUM(Gross_Amount_EGP) AS Total_Gross_EGP,
    SUM(Insurance_Coverage_EGP) AS Total_Insurance_EGP,
    SUM(Patient_Paid_EGP) AS Total_Patient_Paid_EGP,

    CAST(
        SUM(Insurance_Coverage_EGP) * 100.0
        / NULLIF(SUM(Gross_Amount_EGP), 0)
        AS DECIMAL(10,2)
    ) AS Insurance_Coverage_Percentage,

    CAST(
        SUM(Patient_Paid_EGP) * 100.0
        / NULLIF(SUM(Gross_Amount_EGP), 0)
        AS DECIMAL(10,2)
    ) AS Patient_Payment_Percentage,

    SUM(Outstanding_Balance_EGP) AS Total_Outstanding_EGP
FROM Payments;

-- الهدف: حساب المتوسطات وحساب الأعداد والإجماليات من جدول Payments.
SELECT
    Service_Type,
    Payment_Status,
    COUNT(*) AS Payment_Count,
    SUM(Gross_Amount_EGP) AS Total_Gross_EGP,
    SUM(Patient_Paid_EGP) AS Total_Paid_EGP,
    SUM(Outstanding_Balance_EGP) AS Total_Outstanding_EGP,
    AVG(Outstanding_Balance_EGP) AS Average_Outstanding_EGP
FROM Payments
GROUP BY
    Service_Type,
    Payment_Status
ORDER BY
    Service_Type,
    Total_Outstanding_EGP DESC;

-- الهدف: حساب المتوسطات من جدول Payments.
SELECT
    MIN(Gross_Amount_EGP) AS Minimum_Gross_Amount,
    MAX(Gross_Amount_EGP) AS Maximum_Gross_Amount,
    AVG(Gross_Amount_EGP) AS Average_Gross_Amount,

    MIN(Insurance_Coverage_EGP) AS Minimum_Insurance_Coverage,
    MAX(Insurance_Coverage_EGP) AS Maximum_Insurance_Coverage,

    MIN(Patient_Paid_EGP) AS Minimum_Patient_Paid,
    MAX(Patient_Paid_EGP) AS Maximum_Patient_Paid,

    MIN(Outstanding_Balance_EGP) AS Minimum_Outstanding,
    MAX(Outstanding_Balance_EGP) AS Maximum_Outstanding,

    SUM(CASE WHEN Gross_Amount_EGP < 0 THEN 1 ELSE 0 END)
        AS Negative_Gross_Amounts,

    SUM(CASE WHEN Insurance_Coverage_EGP < 0 THEN 1 ELSE 0 END)
        AS Negative_Insurance_Amounts,

    SUM(CASE WHEN Patient_Paid_EGP < 0 THEN 1 ELSE 0 END)
        AS Negative_Patient_Payments,

    SUM(CASE WHEN Outstanding_Balance_EGP < 0 THEN 1 ELSE 0 END)
        AS Negative_Outstanding_Balances

FROM Payments;

-- الهدف: حساب الأعداد والإجماليات من جدول Payments.
SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE
        WHEN ABS(
            Gross_Amount_EGP
            - Insurance_Coverage_EGP
            - Patient_Paid_EGP
            - Outstanding_Balance_EGP
        ) <= 0.01
        THEN 1 ELSE 0
    END) AS Financially_Balanced_Records,

    SUM(CASE
        WHEN ABS(
            Gross_Amount_EGP
            - Insurance_Coverage_EGP
            - Patient_Paid_EGP
            - Outstanding_Balance_EGP
        ) > 0.01
        THEN 1 ELSE 0
    END) AS Financial_Mismatch_Records,

    MAX(ABS(
        Gross_Amount_EGP
        - Insurance_Coverage_EGP
        - Patient_Paid_EGP
        - Outstanding_Balance_EGP
    )) AS Maximum_Financial_Difference

FROM Payments;

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب الأعداد والإجماليات من جدول Payments.
SELECT
    COUNT(*) AS Total_Payments,

    SUM(CASE
        WHEN P.Patient_ID IS NULL THEN 1 ELSE 0
    END) AS Missing_Patient_References,

    SUM(CASE
        WHEN V.Visit_ID IS NULL THEN 1 ELSE 0
    END) AS Missing_Visit_References,

    SUM(CASE
        WHEN PY.Admission_ID IS NOT NULL
         AND A.Admission_ID IS NULL
        THEN 1 ELSE 0
    END) AS Missing_Admission_References,

    SUM(CASE
        WHEN PY.Lab_Order_ID IS NOT NULL
         AND LO.Lab_Order_ID IS NULL
        THEN 1 ELSE 0
    END) AS Missing_Lab_Order_References,

    SUM(CASE
        WHEN PY.Medication_ID IS NOT NULL
         AND M.Medication_ID IS NULL
        THEN 1 ELSE 0
    END) AS Missing_Medication_References,

    SUM(CASE
        WHEN PY.Procedure_ID IS NOT NULL
         AND PR.Procedure_ID IS NULL
        THEN 1 ELSE 0
    END) AS Missing_Procedure_References

FROM Payments PY

LEFT JOIN Patients P
    ON PY.Patient_ID = P.Patient_ID

LEFT JOIN Visits V
    ON PY.Visit_ID = V.Visit_ID

LEFT JOIN Admissions A
    ON PY.Admission_ID = A.Admission_ID

LEFT JOIN Lab_Orders LO
    ON PY.Lab_Order_ID = LO.Lab_Order_ID

LEFT JOIN Medications M
    ON PY.Medication_ID = M.Medication_ID

LEFT JOIN Procedures PR
    ON PY.Procedure_ID = PR.Procedure_ID;

-- الهدف: حساب الأعداد والإجماليات من جدول Payments.
SELECT
    COUNT(*) AS Total_Payments,

    SUM(CASE
        WHEN PY.Admission_ID IS NOT NULL
         AND A.Admission_ID IS NOT NULL
         AND PY.Patient_ID <> A.Patient_ID
        THEN 1 ELSE 0
    END) AS Admission_Patient_Mismatches,

    SUM(CASE
        WHEN PY.Lab_Order_ID IS NOT NULL
         AND LO.Lab_Order_ID IS NOT NULL
         AND PY.Patient_ID <> LO.Patient_ID
        THEN 1 ELSE 0
    END) AS Lab_Patient_Mismatches,

    SUM(CASE
        WHEN PY.Medication_ID IS NOT NULL
         AND M.Medication_ID IS NOT NULL
         AND PY.Patient_ID <> M.Patient_ID
        THEN 1 ELSE 0
    END) AS Medication_Patient_Mismatches,

    SUM(CASE
        WHEN PY.Procedure_ID IS NOT NULL
         AND PR.Procedure_ID IS NOT NULL
         AND PY.Patient_ID <> PR.Patient_ID
        THEN 1 ELSE 0
    END) AS Procedure_Patient_Mismatches

FROM Payments PY

LEFT JOIN Admissions A
    ON PY.Admission_ID = A.Admission_ID

LEFT JOIN Lab_Orders LO
    ON PY.Lab_Order_ID = LO.Lab_Order_ID

LEFT JOIN Medications M
    ON PY.Medication_ID = M.Medication_ID

LEFT JOIN Procedures PR
    ON PY.Procedure_ID = PR.Procedure_ID;

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب الأعداد والإجماليات من جدول Payments.
SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE WHEN Payment_ID IS NULL THEN 1 ELSE 0 END)
        AS Missing_Payment_ID,

    SUM(CASE WHEN Patient_ID IS NULL THEN 1 ELSE 0 END)
        AS Missing_Patient_ID,

    SUM(CASE WHEN Visit_ID IS NULL THEN 1 ELSE 0 END)
        AS Missing_Visit_ID,

    SUM(CASE WHEN Service_Type IS NULL THEN 1 ELSE 0 END)
        AS Missing_Service_Type,

    SUM(CASE WHEN Service_Date IS NULL THEN 1 ELSE 0 END)
        AS Missing_Service_Date,

    SUM(CASE WHEN Gross_Amount_EGP IS NULL THEN 1 ELSE 0 END)
        AS Missing_Gross_Amount,

    SUM(CASE WHEN Insurance_Coverage_EGP IS NULL THEN 1 ELSE 0 END)
        AS Missing_Insurance_Coverage,

    SUM(CASE WHEN Patient_Paid_EGP IS NULL THEN 1 ELSE 0 END)
        AS Missing_Patient_Paid,

    SUM(CASE WHEN Payment_Status IS NULL THEN 1 ELSE 0 END)
        AS Missing_Payment_Status,

    SUM(CASE WHEN Payment_Method IS NULL THEN 1 ELSE 0 END)
        AS Missing_Payment_Method,

    SUM(CASE WHEN Outstanding_Balance_EGP IS NULL THEN 1 ELSE 0 END)
        AS Missing_Outstanding_Balance,

    SUM(CASE WHEN Admission_ID IS NULL THEN 1 ELSE 0 END)
        AS Null_Admission_ID,

    SUM(CASE WHEN Lab_Order_ID IS NULL THEN 1 ELSE 0 END)
        AS Null_Lab_Order_ID,

    SUM(CASE WHEN Medication_ID IS NULL THEN 1 ELSE 0 END)
        AS Null_Medication_ID,

    SUM(CASE WHEN Procedure_ID IS NULL THEN 1 ELSE 0 END)
        AS Null_Procedure_ID,

    COUNT(*) - COUNT(DISTINCT Payment_ID)
        AS Duplicate_Payment_IDs

FROM Payments;

USE Healthcare_Analytics;

GO

-- الهدف: حساب القيم أو الكيانات الفريدة وحساب الأعداد والإجماليات من جدول Patient_Insurance.
SELECT
    COUNT(*) AS Total_Insurance_Records,
    COUNT(DISTINCT Patient_Insurance_ID) AS Unique_Insurance_Records,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Insurance_ID) AS Unique_Insurance_Companies,
    MIN(Start_Date) AS First_Coverage_Start_Date,
    MAX(Start_Date) AS Latest_Coverage_Start_Date,
    MIN(End_Date) AS Earliest_Coverage_End_Date,
    MAX(End_Date) AS Latest_Coverage_End_Date,
    SUM(CASE WHEN End_Date IS NULL THEN 1 ELSE 0 END) AS Open_Ended_Records
FROM Patient_Insurance;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Patient_Insurance.
SELECT
    PI.Insurance_ID,
    I.Insurance_Name,
    COUNT(*) AS Insurance_Records,
    COUNT(DISTINCT PI.Patient_ID) AS Unique_Patients,
    SUM(CASE WHEN PI.End_Date IS NULL THEN 1 ELSE 0 END) AS Open_Ended_Records,
    SUM(CASE WHEN PI.End_Date IS NOT NULL THEN 1 ELSE 0 END) AS Records_With_End_Date
FROM Patient_Insurance PI
LEFT JOIN Insurance I
    ON PI.Insurance_ID = I.Insurance_ID
GROUP BY
    PI.Insurance_ID,
    I.Insurance_Name
ORDER BY Insurance_Records DESC;

-- الهدف: حساب النسب المئوية والتوزيع وحساب القيم أو الكيانات الفريدة من جدول Patient_Insurance.
SELECT
    Member_Status,
    COUNT(*) AS Insurance_Records,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Insurance_ID) AS Unique_Insurance_Companies,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM Patient_Insurance
GROUP BY Member_Status
ORDER BY Insurance_Records DESC;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Patient_Insurance.
SELECT
    YEAR(Start_Date) AS Start_Year,
    MONTH(Start_Date) AS Start_Month,
    COUNT(*) AS New_Insurance_Records,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT Insurance_ID) AS Insurance_Companies
FROM Patient_Insurance
GROUP BY
    YEAR(Start_Date),
    MONTH(Start_Date)
ORDER BY
    Start_Year,
    Start_Month;

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب المتوسطات من جدول Patient_Insurance.
SELECT
    COUNT(*) AS Records_With_End_Date,
    AVG(CAST(DATEDIFF(DAY, Start_Date, End_Date) AS FLOAT))
        AS Average_Coverage_Days,
    MIN(DATEDIFF(DAY, Start_Date, End_Date))
        AS Minimum_Coverage_Days,
    MAX(DATEDIFF(DAY, Start_Date, End_Date))
        AS Maximum_Coverage_Days,
    SUM(CASE
        WHEN End_Date < Start_Date THEN 1 ELSE 0
    END) AS Invalid_Date_Ranges
FROM Patient_Insurance
WHERE End_Date IS NOT NULL;

-- الهدف: حساب المتوسطات وحساب الأعداد والإجماليات من جدول Patient_Insurance.
SELECT
    PI.Insurance_ID,
    I.Insurance_Name,
    COUNT(*) AS Total_Records,
    COUNT(PI.End_Date) AS Records_With_End_Date,
    AVG(
        CASE
            WHEN PI.End_Date IS NOT NULL
             AND PI.End_Date >= PI.Start_Date
            THEN CAST(DATEDIFF(DAY, PI.Start_Date, PI.End_Date) AS FLOAT)
        END
    ) AS Average_Coverage_Days,
    SUM(CASE
        WHEN PI.End_Date IS NULL THEN 1 ELSE 0
    END) AS Open_Ended_Records
FROM Patient_Insurance PI
LEFT JOIN Insurance I
    ON PI.Insurance_ID = I.Insurance_ID
GROUP BY
    PI.Insurance_ID,
    I.Insurance_Name
ORDER BY Total_Records DESC;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Patient_Insurance_Count.
WITH Patient_Insurance_Count AS (
    SELECT
        Patient_ID,
        COUNT(DISTINCT Insurance_ID) AS Insurance_Company_Count,
        COUNT(*) AS Insurance_Record_Count
    FROM Patient_Insurance
    GROUP BY Patient_ID
)
SELECT
    Insurance_Company_Count,
    COUNT(*) AS Number_Of_Patients
FROM Patient_Insurance_Count
GROUP BY Insurance_Company_Count
ORDER BY Insurance_Company_Count;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Patient_Insurance.
SELECT
    PI.Insurance_ID,
    I.Insurance_Name,
    PI.Member_Status,
    COUNT(*) AS Insurance_Records,
    COUNT(DISTINCT PI.Patient_ID) AS Unique_Patients
FROM Patient_Insurance PI
LEFT JOIN Insurance I
    ON PI.Insurance_ID = I.Insurance_ID
GROUP BY
    PI.Insurance_ID,
    I.Insurance_Name,
    PI.Member_Status
ORDER BY
    PI.Insurance_ID,
    Insurance_Records DESC;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Patient_Insurance.
SELECT
    Member_Status,
    CASE
        WHEN End_Date IS NULL THEN 'No End Date'
        ELSE 'Has End Date'
    END AS End_Date_Status,
    COUNT(*) AS Insurance_Records,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients
FROM Patient_Insurance
GROUP BY
    Member_Status,
    CASE
        WHEN End_Date IS NULL THEN 'No End Date'
        ELSE 'Has End Date'
    END
ORDER BY
    Member_Status,
    End_Date_Status;

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب الأعداد والإجماليات من جدول Patient_Insurance.
SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE WHEN Patient_Insurance_ID IS NULL THEN 1 ELSE 0 END)
        AS Missing_Patient_Insurance_ID,

    SUM(CASE WHEN Patient_ID IS NULL THEN 1 ELSE 0 END)
        AS Missing_Patient_ID,

    SUM(CASE WHEN Insurance_ID IS NULL THEN 1 ELSE 0 END)
        AS Missing_Insurance_ID,

    SUM(CASE WHEN Start_Date IS NULL THEN 1 ELSE 0 END)
        AS Missing_Start_Date,

    SUM(CASE WHEN Member_Status IS NULL THEN 1 ELSE 0 END)
        AS Missing_Member_Status,

    SUM(CASE WHEN End_Date IS NULL THEN 1 ELSE 0 END)
        AS Missing_End_Date,

    SUM(CASE
        WHEN End_Date IS NOT NULL
         AND End_Date < Start_Date
        THEN 1 ELSE 0
    END) AS Invalid_Date_Ranges,

    COUNT(*) - COUNT(DISTINCT Patient_Insurance_ID)
        AS Duplicate_Insurance_IDs

FROM Patient_Insurance;

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب الأعداد والإجماليات من جدول Patient_Insurance.
SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE
        WHEN P.Patient_ID IS NULL THEN 1 ELSE 0
    END) AS Missing_Patient_References,

    SUM(CASE
        WHEN I.Insurance_ID IS NULL THEN 1 ELSE 0
    END) AS Missing_Insurance_References

FROM Patient_Insurance PI

LEFT JOIN Patients P
    ON PI.Patient_ID = P.Patient_ID

LEFT JOIN Insurance I
    ON PI.Insurance_ID = I.Insurance_ID;

USE Healthcare_Analytics;

GO

-- الهدف: حساب المتوسطات وحساب القيم أو الكيانات الفريدة من جدول Patients.
SELECT
    COUNT(*) AS Total_Patients,
    COUNT(DISTINCT Patient_ID) AS Unique_Patients,
    MIN(Birth_Date) AS Earliest_Birth_Date,
    MAX(Birth_Date) AS Latest_Birth_Date,
    MIN(Age) AS Minimum_Age,
    MAX(Age) AS Maximum_Age,
    AVG(CAST(Age AS FLOAT)) AS Average_Age,
    MIN(Registration_Date) AS First_Registration_Date,
    MAX(Registration_Date) AS Latest_Registration_Date
FROM Patients;

-- الهدف: حساب المتوسطات وحساب النسب المئوية والتوزيع من جدول Patients.
SELECT
    CASE
        WHEN Age < 5 THEN 'Under 5'
        WHEN Age BETWEEN 5 AND 12 THEN '5-12'
        WHEN Age BETWEEN 13 AND 18 THEN '13-18'
        WHEN Age BETWEEN 19 AND 30 THEN '19-30'
        WHEN Age BETWEEN 31 AND 45 THEN '31-45'
        WHEN Age BETWEEN 46 AND 60 THEN '46-60'
        ELSE 'Above 60'
    END AS Age_Group,
    COUNT(*) AS Patient_Count,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage,
    AVG(CAST(Age AS FLOAT)) AS Average_Age
FROM Patients
GROUP BY
    CASE
        WHEN Age < 5 THEN 'Under 5'
        WHEN Age BETWEEN 5 AND 12 THEN '5-12'
        WHEN Age BETWEEN 13 AND 18 THEN '13-18'
        WHEN Age BETWEEN 19 AND 30 THEN '19-30'
        WHEN Age BETWEEN 31 AND 45 THEN '31-45'
        WHEN Age BETWEEN 46 AND 60 THEN '46-60'
        ELSE 'Above 60'
    END
ORDER BY MIN(Age);

-- الهدف: حساب المتوسطات وحساب النسب المئوية والتوزيع من جدول Patients.
SELECT
    Gender,
    COUNT(*) AS Patient_Count,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage,
    AVG(CAST(Age AS FLOAT)) AS Average_Age
FROM Patients
GROUP BY Gender
ORDER BY Patient_Count DESC;

-- الهدف: حساب المتوسطات وحساب النسب المئوية والتوزيع من جدول Patients.
SELECT
    Nationality,
    COUNT(*) AS Patient_Count,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage,
    AVG(CAST(Age AS FLOAT)) AS Average_Age
FROM Patients
GROUP BY Nationality
ORDER BY Patient_Count DESC;

-- الهدف: حساب النسب المئوية والتوزيع وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Patients.
SELECT
    Location_ID,
    COUNT(*) AS Patient_Count,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM Patients
GROUP BY Location_ID
ORDER BY Patient_Count DESC;

-- الهدف: حساب المتوسطات وحساب النسب المئوية والتوزيع من جدول Patients.
SELECT
    Marital_Status,
    COUNT(*) AS Patient_Count,
    AVG(CAST(Age AS FLOAT)) AS Average_Age,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM Patients
GROUP BY Marital_Status
ORDER BY Patient_Count DESC;

-- الهدف: حساب المتوسطات وحساب النسب المئوية والتوزيع من جدول Patients.
SELECT
    Education_Level,
    COUNT(*) AS Patient_Count,
    AVG(CAST(Age AS FLOAT)) AS Average_Age,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM Patients
GROUP BY Education_Level
ORDER BY Patient_Count DESC;

-- الهدف: حساب المتوسطات وحساب النسب المئوية والتوزيع من جدول Patients.
SELECT
    Employment_Status,
    COUNT(*) AS Patient_Count,
    AVG(CAST(Age AS FLOAT)) AS Average_Age,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM Patients
GROUP BY Employment_Status
ORDER BY Patient_Count DESC;

-- الهدف: حساب المتوسطات وحساب النسب المئوية والتوزيع من جدول Patients.
SELECT
    Smoking_Status,
    COUNT(*) AS Patient_Count,
    AVG(CAST(Age AS FLOAT)) AS Average_Age,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM Patients
GROUP BY Smoking_Status
ORDER BY Patient_Count DESC;

-- الهدف: حساب النسب المئوية والتوزيع وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Patients.
SELECT
    Blood_Type,
    COUNT(*) AS Patient_Count,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM Patients
GROUP BY Blood_Type
ORDER BY Patient_Count DESC;

-- الهدف: حساب المتوسطات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Patients.
SELECT
    YEAR(Registration_Date) AS Registration_Year,
    MONTH(Registration_Date) AS Registration_Month,
    COUNT(*) AS New_Patients,
    AVG(CAST(Age AS FLOAT)) AS Average_Age,
    COUNT(DISTINCT Gender) AS Gender_Categories
FROM Patients
GROUP BY
    YEAR(Registration_Date),
    MONTH(Registration_Date)
ORDER BY
    Registration_Year,
    Registration_Month;

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب القيم أو الكيانات الفريدة من جدول Patients.
SELECT
    COUNT(*) AS Total_Records,

    COUNT(DISTINCT Patient_ID) AS Unique_Patient_IDs,

    COUNT(*) - COUNT(DISTINCT Patient_ID)
        AS Duplicate_Patient_IDs,

    SUM(CASE WHEN Patient_Name IS NULL OR LTRIM(RTRIM(Patient_Name)) = ''
        THEN 1 ELSE 0 END) AS Missing_Patient_Names,

    SUM(CASE WHEN Birth_Date IS NULL THEN 1 ELSE 0 END)
        AS Missing_Birth_Dates,

    SUM(CASE WHEN Age IS NULL THEN 1 ELSE 0 END)
        AS Missing_Ages,

    SUM(CASE WHEN Gender IS NULL OR LTRIM(RTRIM(Gender)) = ''
        THEN 1 ELSE 0 END) AS Missing_Gender,

    SUM(CASE WHEN Nationality IS NULL OR LTRIM(RTRIM(Nationality)) = ''
        THEN 1 ELSE 0 END) AS Missing_Nationality,

    SUM(CASE WHEN Email IS NULL OR LTRIM(RTRIM(Email)) = ''
        THEN 1 ELSE 0 END) AS Missing_Email,

    SUM(CASE WHEN Location_ID IS NULL THEN 1 ELSE 0 END)
        AS Missing_Location_ID,

    SUM(CASE WHEN Registration_Date IS NULL THEN 1 ELSE 0 END)
        AS Missing_Registration_Date,

    SUM(CASE WHEN Age > 120 THEN 1 ELSE 0 END)
        AS Suspicious_Ages,

    SUM(CASE WHEN Birth_Date > Registration_Date THEN 1 ELSE 0 END)
        AS Birth_After_Registration,

    SUM(CASE
        WHEN Age <>
            DATEDIFF(YEAR, Birth_Date, Registration_Date)
            - CASE
                WHEN DATEADD(
                    YEAR,
                    DATEDIFF(YEAR, Birth_Date, Registration_Date),
                    Birth_Date
                ) > Registration_Date
                THEN 1 ELSE 0
              END
        THEN 1 ELSE 0
    END) AS Age_BirthDate_Mismatches,

    COUNT(DISTINCT Email) AS Unique_Emails

FROM Patients;

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب الأعداد والإجماليات من جدول Patients.
SELECT
    COUNT(*) AS Total_Patients,
    COUNT(DISTINCT P.Location_ID) AS Patient_Locations,

    SUM(CASE
        WHEN L.Location_ID IS NULL THEN 1 ELSE 0
    END) AS Missing_Location_References

FROM Patients P
LEFT JOIN Dim_Locations L
    ON P.Location_ID = L.Location_ID;

USE Healthcare_Analytics;

GO

-- الهدف: حساب المتوسطات وحساب القيم أو الكيانات الفريدة من جدول Hospitals.
SELECT
    COUNT(*) AS Total_Hospitals,
    COUNT(DISTINCT Hospital_ID) AS Unique_Hospitals,
    COUNT(DISTINCT Hospital_Name) AS Unique_Hospital_Names,
    COUNT(DISTINCT Facility_Type) AS Facility_Types,
    COUNT(DISTINCT Ownership_Type) AS Ownership_Types,
    SUM(Bed_Capacity) AS Total_Bed_Capacity,
    AVG(CAST(Bed_Capacity AS FLOAT)) AS Average_Bed_Capacity,
    MIN(Bed_Capacity) AS Minimum_Bed_Capacity,
    MAX(Bed_Capacity) AS Maximum_Bed_Capacity,
    MIN(Opening_Year) AS Earliest_Opening_Year,
    MAX(Opening_Year) AS Latest_Opening_Year
FROM Hospitals;

-- الهدف: حساب المتوسطات وحساب الأعداد والإجماليات من جدول Hospitals.
SELECT
    Facility_Type,
    COUNT(*) AS Hospital_Count,
    SUM(Bed_Capacity) AS Total_Bed_Capacity,
    AVG(CAST(Bed_Capacity AS FLOAT)) AS Average_Bed_Capacity,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Hospital_Percentage
FROM Hospitals
GROUP BY Facility_Type
ORDER BY Hospital_Count DESC;

-- الهدف: حساب المتوسطات وحساب الأعداد والإجماليات من جدول Hospitals.
SELECT
    Ownership_Type,
    COUNT(*) AS Hospital_Count,
    SUM(Bed_Capacity) AS Total_Bed_Capacity,
    AVG(CAST(Bed_Capacity AS FLOAT)) AS Average_Bed_Capacity,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Hospital_Percentage
FROM Hospitals
GROUP BY Ownership_Type
ORDER BY Hospital_Count DESC;

-- الهدف: حساب المتوسطات وحساب الأعداد والإجماليات من جدول Hospitals.
SELECT
    CASE
        WHEN Emergency_Available = 1 THEN 'Available'
        ELSE 'Not Available'
    END AS Emergency_Status,
    COUNT(*) AS Hospital_Count,
    SUM(Bed_Capacity) AS Total_Bed_Capacity,
    AVG(CAST(Bed_Capacity AS FLOAT)) AS Average_Bed_Capacity,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Hospital_Percentage
FROM Hospitals
GROUP BY Emergency_Available
ORDER BY Hospital_Count DESC;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Hospitals.
SELECT
    Hospital_ID,
    Hospital_Name,
    Facility_Type,
    Ownership_Type,
    Bed_Capacity,
    Emergency_Available,
    Location_ID,
    Opening_Year
FROM Hospitals
ORDER BY Bed_Capacity DESC;

-- الهدف: حساب المتوسطات وحساب الأعداد والإجماليات من جدول Hospitals.
SELECT
    Location_ID,
    COUNT(*) AS Hospital_Count,
    SUM(Bed_Capacity) AS Total_Bed_Capacity,
    AVG(CAST(Bed_Capacity AS FLOAT)) AS Average_Bed_Capacity,
    SUM(CASE
        WHEN Emergency_Available = 1 THEN 1 ELSE 0
    END) AS Hospitals_With_Emergency,
    SUM(CASE
        WHEN Emergency_Available = 0 THEN 1 ELSE 0
    END) AS Hospitals_Without_Emergency
FROM Hospitals
GROUP BY Location_ID
ORDER BY Hospital_Count DESC, Total_Bed_Capacity DESC;

-- الهدف: حساب المتوسطات وحساب الأعداد والإجماليات من جدول Hospitals.
SELECT
    Opening_Year,
    COUNT(*) AS Hospital_Count,
    SUM(Bed_Capacity) AS Total_Bed_Capacity,
    AVG(CAST(Bed_Capacity AS FLOAT)) AS Average_Bed_Capacity,
    SUM(CASE
        WHEN Emergency_Available = 1 THEN 1 ELSE 0
    END) AS Hospitals_With_Emergency
FROM Hospitals
GROUP BY Opening_Year
ORDER BY Opening_Year;

-- الهدف: حساب الأعداد والإجماليات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Hospitals.
SELECT
    CASE
        WHEN Bed_Capacity < 50 THEN 'Small: Under 50 Beds'
        WHEN Bed_Capacity BETWEEN 50 AND 149 THEN 'Medium: 50-149 Beds'
        WHEN Bed_Capacity BETWEEN 150 AND 299 THEN 'Large: 150-299 Beds'
        ELSE 'Very Large: 300+ Beds'
    END AS Capacity_Group,
    COUNT(*) AS Hospital_Count,
    SUM(Bed_Capacity) AS Total_Bed_Capacity,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Hospital_Percentage
FROM Hospitals
GROUP BY
    CASE
        WHEN Bed_Capacity < 50 THEN 'Small: Under 50 Beds'
        WHEN Bed_Capacity BETWEEN 50 AND 149 THEN 'Medium: 50-149 Beds'
        WHEN Bed_Capacity BETWEEN 150 AND 299 THEN 'Large: 150-299 Beds'
        ELSE 'Very Large: 300+ Beds'
    END
ORDER BY MIN(Bed_Capacity);

-- الهدف: حساب المتوسطات وحساب الأعداد والإجماليات من جدول Hospitals.
SELECT
    Facility_Type,
    Ownership_Type,
    CASE
        WHEN Emergency_Available = 1 THEN 'Available'
        ELSE 'Not Available'
    END AS Emergency_Status,
    COUNT(*) AS Hospital_Count,
    SUM(Bed_Capacity) AS Total_Bed_Capacity,
    AVG(CAST(Bed_Capacity AS FLOAT)) AS Average_Bed_Capacity
FROM Hospitals
GROUP BY
    Facility_Type,
    Ownership_Type,
    Emergency_Available
ORDER BY Hospital_Count DESC;

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب القيم أو الكيانات الفريدة من جدول Hospitals.
SELECT
    COUNT(*) AS Total_Records,

    COUNT(DISTINCT Hospital_ID) AS Unique_Hospital_IDs,

    COUNT(*) - COUNT(DISTINCT Hospital_ID)
        AS Duplicate_Hospital_IDs,

    COUNT(DISTINCT Hospital_Name) AS Unique_Hospital_Names,

    SUM(CASE
        WHEN Hospital_Name IS NULL OR LTRIM(RTRIM(Hospital_Name)) = ''
        THEN 1 ELSE 0
    END) AS Missing_Hospital_Names,

    SUM(CASE
        WHEN Facility_Type IS NULL OR LTRIM(RTRIM(Facility_Type)) = ''
        THEN 1 ELSE 0
    END) AS Missing_Facility_Type,

    SUM(CASE
        WHEN Ownership_Type IS NULL OR LTRIM(RTRIM(Ownership_Type)) = ''
        THEN 1 ELSE 0
    END) AS Missing_Ownership_Type,

    SUM(CASE
        WHEN Location_ID IS NULL OR LTRIM(RTRIM(Location_ID)) = ''
        THEN 1 ELSE 0
    END) AS Missing_Location_ID,

    SUM(CASE
        WHEN Bed_Capacity <= 0 THEN 1 ELSE 0
    END) AS Invalid_Bed_Capacity,

    SUM(CASE
        WHEN Opening_Year <= 0
          OR Opening_Year > YEAR(GETDATE())
        THEN 1 ELSE 0
    END) AS Invalid_Opening_Year,

    SUM(CASE
        WHEN Emergency_Available NOT IN (0, 1)
        THEN 1 ELSE 0
    END) AS Invalid_Emergency_Values

FROM Hospitals;

USE Healthcare_Analytics;

GO

-- الهدف: حساب المتوسطات وحساب القيم أو الكيانات الفريدة من جدول Departments.
SELECT
    COUNT(*) AS Total_Departments,
    COUNT(DISTINCT Department_ID) AS Unique_Departments,
    COUNT(DISTINCT Department_Name) AS Unique_Department_Names,
    COUNT(DISTINCT Hospital_ID) AS Hospitals_With_Departments,
    COUNT(DISTINCT Department_Category) AS Department_Categories,
    SUM(Capacity) AS Total_Department_Capacity,
    AVG(CAST(Capacity AS FLOAT)) AS Average_Department_Capacity,
    MIN(Capacity) AS Minimum_Department_Capacity,
    MAX(Capacity) AS Maximum_Department_Capacity
FROM Departments;

-- الهدف: حساب المتوسطات وحساب الأعداد والإجماليات من جدول Departments.
SELECT
    D.Hospital_ID,
    H.Hospital_Name,
    H.Facility_Type,
    COUNT(*) AS Department_Count,
    SUM(D.Capacity) AS Total_Department_Capacity,
    AVG(CAST(D.Capacity AS FLOAT)) AS Average_Department_Capacity
FROM Departments D
LEFT JOIN Hospitals H
    ON D.Hospital_ID = H.Hospital_ID
GROUP BY
    D.Hospital_ID,
    H.Hospital_Name,
    H.Facility_Type
ORDER BY Department_Count DESC;

-- الهدف: حساب المتوسطات وحساب الأعداد والإجماليات من جدول Departments.
SELECT
    Department_Category,
    COUNT(*) AS Department_Count,
    COUNT(DISTINCT Hospital_ID) AS Hospitals_Count,
    SUM(Capacity) AS Total_Capacity,
    AVG(CAST(Capacity AS FLOAT)) AS Average_Capacity,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Department_Percentage
FROM Departments
GROUP BY Department_Category
ORDER BY Department_Count DESC;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Departments.
SELECT
    Department_ID,
    Department_Name,
    Department_Category,
    Hospital_ID,
    Floor_or_Unit,
    Capacity
FROM Departments
ORDER BY Capacity DESC, Department_Name;

-- الهدف: حساب المتوسطات وحساب الأعداد والإجماليات من جدول Departments.
SELECT
    Floor_or_Unit,
    COUNT(*) AS Department_Count,
    COUNT(DISTINCT Hospital_ID) AS Hospitals_Count,
    SUM(Capacity) AS Total_Capacity,
    AVG(CAST(Capacity AS FLOAT)) AS Average_Capacity
FROM Departments
GROUP BY Floor_or_Unit
ORDER BY Department_Count DESC;

-- الهدف: حساب المتوسطات وحساب الأعداد والإجماليات من جدول Departments.
SELECT
    Department_Category,
    COUNT(*) AS Department_Count,
    SUM(Capacity) AS Total_Capacity,
    MIN(Capacity) AS Minimum_Capacity,
    MAX(Capacity) AS Maximum_Capacity,
    AVG(CAST(Capacity AS FLOAT)) AS Average_Capacity
FROM Departments
GROUP BY Department_Category
ORDER BY Total_Capacity DESC;

-- الهدف: حساب الأعداد والإجماليات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Departments.
SELECT
    CASE
        WHEN Capacity <= 5 THEN 'Very Small: 1-5'
        WHEN Capacity BETWEEN 6 AND 10 THEN 'Small: 6-10'
        WHEN Capacity BETWEEN 11 AND 20 THEN 'Medium: 11-20'
        WHEN Capacity BETWEEN 21 AND 50 THEN 'Large: 21-50'
        ELSE 'Very Large: Above 50'
    END AS Capacity_Group,
    COUNT(*) AS Department_Count,
    SUM(Capacity) AS Total_Capacity,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Department_Percentage
FROM Departments
GROUP BY
    CASE
        WHEN Capacity <= 5 THEN 'Very Small: 1-5'
        WHEN Capacity BETWEEN 6 AND 10 THEN 'Small: 6-10'
        WHEN Capacity BETWEEN 11 AND 20 THEN 'Medium: 11-20'
        WHEN Capacity BETWEEN 21 AND 50 THEN 'Large: 21-50'
        ELSE 'Very Large: Above 50'
    END
ORDER BY MIN(Capacity);

-- الهدف: حساب المتوسطات وحساب الأعداد والإجماليات من جدول Departments.
SELECT
    H.Hospital_Name,
    D.Department_Category,
    COUNT(*) AS Department_Count,
    SUM(D.Capacity) AS Total_Capacity,
    AVG(CAST(D.Capacity AS FLOAT)) AS Average_Capacity
FROM Departments D
LEFT JOIN Hospitals H
    ON D.Hospital_ID = H.Hospital_ID
GROUP BY
    H.Hospital_Name,
    D.Department_Category
ORDER BY
    H.Hospital_Name,
    Department_Count DESC;

-- الهدف: حساب الأعداد والإجماليات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Departments.
SELECT
    H.Hospital_Name,
    D.Floor_or_Unit,
    COUNT(*) AS Department_Count,
    SUM(D.Capacity) AS Total_Capacity
FROM Departments D
LEFT JOIN Hospitals H
    ON D.Hospital_ID = H.Hospital_ID
GROUP BY
    H.Hospital_Name,
    D.Floor_or_Unit
ORDER BY
    H.Hospital_Name,
    Department_Count DESC;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Departments.
SELECT
    D.Hospital_ID,
    D.Department_Name,
    D.Department_Category,
    D.Capacity,
    RANK() OVER (
        PARTITION BY D.Hospital_ID
        ORDER BY D.Capacity DESC
    ) AS Capacity_Rank
FROM Departments D
ORDER BY
    D.Hospital_ID,
    Capacity_Rank;

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب القيم أو الكيانات الفريدة من جدول Departments.
SELECT
    COUNT(*) AS Total_Records,

    COUNT(DISTINCT D.Department_ID) AS Unique_Department_IDs,

    COUNT(*) - COUNT(DISTINCT D.Department_ID)
        AS Duplicate_Department_IDs,

    SUM(CASE
        WHEN D.Department_Name IS NULL
          OR LTRIM(RTRIM(D.Department_Name)) = ''
        THEN 1 ELSE 0
    END) AS Missing_Department_Names,

    SUM(CASE
        WHEN D.Department_Category IS NULL
          OR LTRIM(RTRIM(D.Department_Category)) = ''
        THEN 1 ELSE 0
    END) AS Missing_Department_Categories,

    SUM(CASE
        WHEN D.Floor_or_Unit IS NULL
          OR LTRIM(RTRIM(D.Floor_or_Unit)) = ''
        THEN 1 ELSE 0
    END) AS Missing_Floor_or_Unit,

    SUM(CASE
        WHEN D.Capacity <= 0 THEN 1 ELSE 0
    END) AS Invalid_Capacity,

    SUM(CASE
        WHEN D.Hospital_ID IS NULL THEN 1 ELSE 0
    END) AS Missing_Hospital_ID,

    SUM(CASE
        WHEN H.Hospital_ID IS NULL THEN 1 ELSE 0
    END) AS Missing_Hospital_References

FROM Departments D
LEFT JOIN Hospitals H
    ON D.Hospital_ID = H.Hospital_ID;

USE Healthcare_Analytics;

GO

-- الهدف: حساب المتوسطات وحساب القيم أو الكيانات الفريدة من جدول Doctors.
SELECT
    COUNT(*) AS Total_Doctors,
    COUNT(DISTINCT Doctor_ID) AS Unique_Doctors,
    COUNT(DISTINCT Doctor_Name) AS Unique_Doctor_Names,
    COUNT(DISTINCT Specialty) AS Total_Specialties,
    COUNT(DISTINCT Department_ID) AS Departments_With_Doctors,
    COUNT(DISTINCT Hospital_ID) AS Hospitals_With_Doctors,
    AVG(CAST(Experience_Years AS FLOAT)) AS Average_Experience_Years,
    MIN(Experience_Years) AS Minimum_Experience_Years,
    MAX(Experience_Years) AS Maximum_Experience_Years
FROM Doctors;

-- الهدف: حساب المتوسطات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Doctors.
SELECT
    Specialty,
    COUNT(*) AS Doctor_Count,
    COUNT(DISTINCT Hospital_ID) AS Hospitals_Count,
    COUNT(DISTINCT Department_ID) AS Departments_Count,
    AVG(CAST(Experience_Years AS FLOAT)) AS Average_Experience_Years,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Doctor_Percentage
FROM Doctors
GROUP BY Specialty
ORDER BY Doctor_Count DESC;

-- الهدف: حساب المتوسطات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Doctors.
SELECT
    D.Hospital_ID,
    H.Hospital_Name,
    H.Facility_Type,
    COUNT(*) AS Doctor_Count,
    COUNT(DISTINCT D.Specialty) AS Specialties_Count,
    COUNT(DISTINCT D.Department_ID) AS Departments_Count,
    AVG(CAST(D.Experience_Years AS FLOAT)) AS Average_Experience_Years
FROM Doctors D
LEFT JOIN Hospitals H
    ON D.Hospital_ID = H.Hospital_ID
GROUP BY
    D.Hospital_ID,
    H.Hospital_Name,
    H.Facility_Type
ORDER BY Doctor_Count DESC;

-- الهدف: حساب المتوسطات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Doctors.
SELECT
    D.Department_ID,
    DP.Department_Name,
    DP.Department_Category,
    D.Hospital_ID,
    H.Hospital_Name,
    COUNT(*) AS Doctor_Count,
    COUNT(DISTINCT D.Specialty) AS Specialties_Count,
    AVG(CAST(D.Experience_Years AS FLOAT)) AS Average_Experience_Years
FROM Doctors D
LEFT JOIN Departments DP
    ON D.Department_ID = DP.Department_ID
LEFT JOIN Hospitals H
    ON D.Hospital_ID = H.Hospital_ID
GROUP BY
    D.Department_ID,
    DP.Department_Name,
    DP.Department_Category,
    D.Hospital_ID,
    H.Hospital_Name
ORDER BY Doctor_Count DESC;

-- الهدف: حساب المتوسطات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Doctors.
SELECT
    CASE
        WHEN Experience_Years < 5 THEN '0-4 Years'
        WHEN Experience_Years BETWEEN 5 AND 9 THEN '5-9 Years'
        WHEN Experience_Years BETWEEN 10 AND 14 THEN '10-14 Years'
        WHEN Experience_Years BETWEEN 15 AND 19 THEN '15-19 Years'
        ELSE '20+ Years'
    END AS Experience_Group,
    COUNT(*) AS Doctor_Count,
    AVG(CAST(Experience_Years AS FLOAT)) AS Average_Experience_Years,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Doctor_Percentage
FROM Doctors
GROUP BY
    CASE
        WHEN Experience_Years < 5 THEN '0-4 Years'
        WHEN Experience_Years BETWEEN 5 AND 9 THEN '5-9 Years'
        WHEN Experience_Years BETWEEN 10 AND 14 THEN '10-14 Years'
        WHEN Experience_Years BETWEEN 15 AND 19 THEN '15-19 Years'
        ELSE '20+ Years'
    END
ORDER BY MIN(Experience_Years);

-- الهدف: حساب المتوسطات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Doctors.
SELECT
    Employment_Type,
    COUNT(*) AS Doctor_Count,
    AVG(CAST(Experience_Years AS FLOAT)) AS Average_Experience_Years,
    COUNT(DISTINCT Specialty) AS Specialties_Count,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Doctor_Percentage
FROM Doctors
GROUP BY Employment_Type
ORDER BY Doctor_Count DESC;

-- الهدف: حساب المتوسطات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Doctors.
SELECT
    Gender,
    COUNT(*) AS Doctor_Count,
    AVG(CAST(Experience_Years AS FLOAT)) AS Average_Experience_Years,
    COUNT(DISTINCT Specialty) AS Specialties_Count,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Doctor_Percentage
FROM Doctors
GROUP BY Gender
ORDER BY Doctor_Count DESC;

-- الهدف: حساب المتوسطات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Doctors.
SELECT
    Specialty,
    COUNT(*) AS Doctor_Count,
    MIN(Experience_Years) AS Minimum_Experience,
    MAX(Experience_Years) AS Maximum_Experience,
    AVG(CAST(Experience_Years AS FLOAT)) AS Average_Experience,
    SUM(CASE
        WHEN Experience_Years >= 10 THEN 1 ELSE 0
    END) AS Doctors_With_10Plus_Years,
    SUM(CASE
        WHEN Experience_Years < 5 THEN 1 ELSE 0
    END) AS Doctors_With_Less_Than_5_Years
FROM Doctors
GROUP BY Specialty
ORDER BY Average_Experience DESC;

-- الهدف: حساب المتوسطات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Doctors.
SELECT
    H.Hospital_Name,
    D.Specialty,
    COUNT(*) AS Doctor_Count,
    AVG(CAST(D.Experience_Years AS FLOAT)) AS Average_Experience_Years
FROM Doctors D
LEFT JOIN Hospitals H
    ON D.Hospital_ID = H.Hospital_ID
GROUP BY
    H.Hospital_Name,
    D.Specialty
ORDER BY
    H.Hospital_Name,
    Doctor_Count DESC;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Doctors.
SELECT
    Doctor_ID,
    Doctor_Name,
    Specialty,
    Hospital_ID,
    Department_ID,
    Experience_Years,
    Gender,
    Employment_Type,
    RANK() OVER (
        PARTITION BY Specialty
        ORDER BY Experience_Years DESC
    ) AS Experience_Rank
FROM Doctors
ORDER BY
    Specialty,
    Experience_Rank;

-- الهدف: حساب المتوسطات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Doctors.
SELECT
    DP.Department_Name,
    DP.Department_Category,
    D.Employment_Type,
    COUNT(*) AS Doctor_Count,
    AVG(CAST(D.Experience_Years AS FLOAT)) AS Average_Experience_Years
FROM Doctors D
LEFT JOIN Departments DP
    ON D.Department_ID = DP.Department_ID
GROUP BY
    DP.Department_Name,
    DP.Department_Category,
    D.Employment_Type
ORDER BY
    DP.Department_Name,
    Doctor_Count DESC;

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب القيم أو الكيانات الفريدة من جدول Doctors.
SELECT
    COUNT(*) AS Total_Records,

    COUNT(DISTINCT D.Doctor_ID) AS Unique_Doctor_IDs,

    COUNT(*) - COUNT(DISTINCT D.Doctor_ID)
        AS Duplicate_Doctor_IDs,

    SUM(CASE
        WHEN D.Doctor_Name IS NULL
          OR LTRIM(RTRIM(D.Doctor_Name)) = ''
        THEN 1 ELSE 0
    END) AS Missing_Doctor_Names,

    SUM(CASE
        WHEN D.Specialty IS NULL
          OR LTRIM(RTRIM(D.Specialty)) = ''
        THEN 1 ELSE 0
    END) AS Missing_Specialties,

    SUM(CASE
        WHEN D.Department_ID IS NULL THEN 1 ELSE 0
    END) AS Missing_Department_IDs,

    SUM(CASE
        WHEN D.Hospital_ID IS NULL THEN 1 ELSE 0
    END) AS Missing_Hospital_IDs,

    SUM(CASE
        WHEN D.Experience_Years < 0 THEN 1 ELSE 0
    END) AS Invalid_Experience_Years,

    SUM(CASE
        WHEN D.Experience_Years > 60 THEN 1 ELSE 0
    END) AS Suspicious_Experience_Years,

    SUM(CASE
        WHEN DP.Department_ID IS NULL THEN 1 ELSE 0
    END) AS Missing_Department_References,

    SUM(CASE
        WHEN H.Hospital_ID IS NULL THEN 1 ELSE 0
    END) AS Missing_Hospital_References,

    SUM(CASE
        WHEN DP.Department_ID IS NOT NULL
         AND DP.Hospital_ID <> D.Hospital_ID
        THEN 1 ELSE 0
    END) AS Department_Hospital_Mismatches

FROM Doctors D
LEFT JOIN Departments DP
    ON D.Department_ID = DP.Department_ID
LEFT JOIN Hospitals H
    ON D.Hospital_ID = H.Hospital_ID;

USE Healthcare_Analytics;

GO

-- الهدف: حساب القيم أو الكيانات الفريدة وحساب الأعداد والإجماليات من جدول Providers.
SELECT
    COUNT(*) AS Total_Providers,
    COUNT(DISTINCT Provider_ID) AS Unique_Providers,
    COUNT(DISTINCT Provider_Name) AS Unique_Provider_Names,
    COUNT(DISTINCT Provider_Type) AS Provider_Types,
    COUNT(DISTINCT Hospital_ID) AS Hospitals_With_Providers,
    COUNT(DISTINCT Location_ID) AS Locations_With_Providers
FROM Providers;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Providers.
SELECT
    Provider_Type,
    COUNT(*) AS Provider_Count,
    COUNT(DISTINCT Hospital_ID) AS Hospitals_Count,
    COUNT(DISTINCT Location_ID) AS Locations_Count,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Provider_Percentage
FROM Providers
GROUP BY Provider_Type
ORDER BY Provider_Count DESC;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Providers.
SELECT
    P.Hospital_ID,
    H.Hospital_Name,
    H.Facility_Type,
    COUNT(*) AS Provider_Count,
    COUNT(DISTINCT P.Provider_Type) AS Provider_Types,
    COUNT(DISTINCT P.Location_ID) AS Locations_Count
FROM Providers P
LEFT JOIN Hospitals H
    ON P.Hospital_ID = H.Hospital_ID
GROUP BY
    P.Hospital_ID,
    H.Hospital_Name,
    H.Facility_Type
ORDER BY Provider_Count DESC;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Providers.
SELECT
    P.Location_ID,
    L.City,
    L.District,
    L.Location_Type,
    COUNT(*) AS Provider_Count,
    COUNT(DISTINCT P.Provider_Type) AS Provider_Types,
    COUNT(DISTINCT P.Hospital_ID) AS Hospitals_Count
FROM Providers P
LEFT JOIN Dim_Locations L
    ON P.Location_ID = L.Location_ID
GROUP BY
    P.Location_ID,
    L.City,
    L.District,
    L.Location_Type
ORDER BY Provider_Count DESC;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Providers.
SELECT
    H.Hospital_Name,
    P.Provider_Type,
    COUNT(*) AS Provider_Count,
    COUNT(DISTINCT P.Location_ID) AS Locations_Count
FROM Providers P
LEFT JOIN Hospitals H
    ON P.Hospital_ID = H.Hospital_ID
GROUP BY
    H.Hospital_Name,
    P.Provider_Type
ORDER BY
    H.Hospital_Name,
    Provider_Count DESC;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Providers.
SELECT
    L.City,
    L.District,
    P.Provider_Type,
    COUNT(*) AS Provider_Count,
    COUNT(DISTINCT P.Hospital_ID) AS Hospitals_Count
FROM Providers P
LEFT JOIN Dim_Locations L
    ON P.Location_ID = L.Location_ID
GROUP BY
    L.City,
    L.District,
    P.Provider_Type
ORDER BY
    L.City,
    L.District,
    Provider_Count DESC;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Providers.
SELECT
    P.Hospital_ID,
    H.Hospital_Name,
    P.Location_ID,
    L.City,
    L.District,
    COUNT(*) AS Provider_Count,
    COUNT(DISTINCT P.Provider_Type) AS Provider_Types
FROM Providers P
LEFT JOIN Hospitals H
    ON P.Hospital_ID = H.Hospital_ID
LEFT JOIN Dim_Locations L
    ON P.Location_ID = L.Location_ID
GROUP BY
    P.Hospital_ID,
    H.Hospital_Name,
    P.Location_ID,
    L.City,
    L.District
ORDER BY
    H.Hospital_Name,
    Provider_Count DESC;

-- الهدف: حساب الأعداد والإجماليات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Providers.
SELECT
    P.Hospital_ID,
    H.Hospital_Name,
    COUNT(DISTINCT P.Provider_Type) AS Provider_Types_Count,
    COUNT(*) AS Total_Providers,
    COUNT(DISTINCT P.Location_ID) AS Locations_Count
FROM Providers P
LEFT JOIN Hospitals H
    ON P.Hospital_ID = H.Hospital_ID
GROUP BY
    P.Hospital_ID,
    H.Hospital_Name
ORDER BY Provider_Types_Count DESC;

-- الهدف: حساب الأعداد والإجماليات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Providers.
SELECT
    Provider_Type,
    COUNT(*) AS Total_Providers,
    COUNT(DISTINCT Hospital_ID) AS Hospitals_Count,
    COUNT(DISTINCT Location_ID) AS Locations_Count,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Overall_Percentage
FROM Providers
GROUP BY Provider_Type
ORDER BY Overall_Percentage DESC;

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب القيم أو الكيانات الفريدة من جدول Providers.
SELECT
    COUNT(*) AS Total_Records,

    COUNT(DISTINCT P.Provider_ID) AS Unique_Provider_IDs,

    COUNT(*) - COUNT(DISTINCT P.Provider_ID)
        AS Duplicate_Provider_IDs,

    SUM(CASE
        WHEN P.Provider_Name IS NULL
          OR LTRIM(RTRIM(P.Provider_Name)) = ''
        THEN 1 ELSE 0
    END) AS Missing_Provider_Names,

    SUM(CASE
        WHEN P.Provider_Type IS NULL
          OR LTRIM(RTRIM(P.Provider_Type)) = ''
        THEN 1 ELSE 0
    END) AS Missing_Provider_Types,

    SUM(CASE
        WHEN P.Hospital_ID IS NULL THEN 1 ELSE 0
    END) AS Missing_Hospital_IDs,

    SUM(CASE
        WHEN P.Location_ID IS NULL THEN 1 ELSE 0
    END) AS Missing_Location_IDs,

    SUM(CASE
        WHEN H.Hospital_ID IS NULL THEN 1 ELSE 0
    END) AS Missing_Hospital_References,

    SUM(CASE
        WHEN L.Location_ID IS NULL THEN 1 ELSE 0
    END) AS Missing_Location_References,

    SUM(CASE
        WHEN H.Hospital_ID IS NOT NULL
         AND H.Location_ID <> P.Location_ID
        THEN 1 ELSE 0
    END) AS Hospital_Location_Mismatches

FROM Providers P
LEFT JOIN Hospitals H
    ON P.Hospital_ID = H.Hospital_ID
LEFT JOIN Dim_Locations L
    ON P.Location_ID = L.Location_ID;

USE Healthcare_Analytics;

GO

-- الهدف: حساب القيم أو الكيانات الفريدة وحساب الأعداد والإجماليات من جدول Date.
SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT [Date]) AS Unique_Dates,
    MIN([Date]) AS First_Date,
    MAX([Date]) AS Last_Date,
    COUNT(DISTINCT [Year]) AS Total_Years,
    COUNT(DISTINCT [Month_Name]) AS Unique_Month_Names,
    COUNT(DISTINCT [Day_Name]) AS Unique_Day_Names
FROM [Date];

-- الهدف: حساب الأعداد والإجماليات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Date.
SELECT
    [Year],
    COUNT(*) AS Total_Days,
    MIN([Date]) AS First_Date,
    MAX([Date]) AS Last_Date,
    COUNT(DISTINCT [Month_Number]) AS Months_Count,
    SUM(CASE WHEN Is_Weekend = 1 THEN 1 ELSE 0 END) AS Weekend_Days,
    SUM(CASE WHEN Is_Weekend = 0 THEN 1 ELSE 0 END) AS Weekdays
FROM [Date]
GROUP BY [Year]
ORDER BY [Year];

-- الهدف: حساب الأعداد والإجماليات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Date.
SELECT
    [Year],
    [Month_Number],
    [Month_Name],
    COUNT(*) AS Total_Days,
    MIN([Date]) AS First_Date,
    MAX([Date]) AS Last_Date,
    SUM(CASE WHEN Is_Weekend = 1 THEN 1 ELSE 0 END) AS Weekend_Days
FROM [Date]
GROUP BY
    [Year],
    [Month_Number],
    [Month_Name]
ORDER BY
    [Year],
    [Month_Number];

-- الهدف: حساب النسب المئوية والتوزيع وحساب الأعداد والإجماليات من جدول Date.
SELECT
    [Day_Name],
    COUNT(*) AS Total_Days,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM [Date]
GROUP BY [Day_Name]
ORDER BY Total_Days DESC;

-- الهدف: حساب النسب المئوية والتوزيع وحساب الأعداد والإجماليات من جدول Date.
SELECT
    Is_Weekend,
    COUNT(*) AS Total_Days,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM [Date]
GROUP BY Is_Weekend
ORDER BY Is_Weekend;

-- الهدف: حساب الأعداد والإجماليات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Date.
SELECT
    [Year],
    [Quarter],
    COUNT(*) AS Total_Days,
    MIN([Date]) AS First_Date,
    MAX([Date]) AS Last_Date
FROM [Date]
GROUP BY
    [Year],
    [Quarter]
ORDER BY
    [Year],
    [Quarter];

-- الهدف: فحص القيم المفقودة أو غير الصالحة من جدول Date.
SELECT
    MIN([Date]) AS First_Date,
    MAX([Date]) AS Last_Date,
    COUNT(*) AS Existing_Days,
    DATEDIFF(DAY, MIN([Date]), MAX([Date])) + 1 AS Expected_Days,
    (DATEDIFF(DAY, MIN([Date]), MAX([Date])) + 1) - COUNT(*) AS Missing_Days
FROM [Date];

-- الهدف: فحص التكرارات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Date.
SELECT
    [Date],
    COUNT(*) AS Duplicate_Count
FROM [Date]
GROUP BY [Date]
HAVING COUNT(*) > 1
ORDER BY [Date];

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب الأعداد والإجماليات من جدول Date.
SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE
        WHEN [Year] <> YEAR([Date])
        THEN 1 ELSE 0
    END) AS Year_Mismatches,

    SUM(CASE
        WHEN [Month_Number] <> MONTH([Date])
        THEN 1 ELSE 0
    END) AS Month_Number_Mismatches,

    SUM(CASE
        WHEN [Day] <> DAY([Date])
        THEN 1 ELSE 0
    END) AS Day_Mismatches,

    SUM(CASE
        WHEN [Quarter] <> DATEPART(QUARTER, [Date])
        THEN 1 ELSE 0
    END) AS Quarter_Mismatches,

    SUM(CASE
        WHEN [Week_Number] NOT BETWEEN 1 AND 53
        THEN 1 ELSE 0
    END) AS Invalid_Week_Numbers,

    SUM(CASE
        WHEN Is_Weekend IS NULL
        THEN 1 ELSE 0
    END) AS Missing_Weekend_Flags

FROM [Date];

-- الهدف: حساب الأعداد والإجماليات من جدول Date.
SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE
        WHEN [Month_Name] <> DATENAME(MONTH, [Date])
        THEN 1 ELSE 0
    END) AS Month_Name_Mismatches,

    SUM(CASE
        WHEN [Day_Name] <> DATENAME(WEEKDAY, [Date])
        THEN 1 ELSE 0
    END) AS Day_Name_Mismatches

FROM [Date];

-- الهدف: حساب الأعداد والإجماليات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Date.
SELECT
    [Day_Name],
    Is_Weekend,
    COUNT(*) AS Total_Days
FROM [Date]
GROUP BY
    [Day_Name],
    Is_Weekend
ORDER BY
    [Day_Name],
    Is_Weekend;

-- الهدف: فحص القيم المفقودة أو غير الصالحة من جدول Date.
SELECT
    SUM(CASE WHEN [Date] IS NULL THEN 1 ELSE 0 END) AS Missing_Dates,
    SUM(CASE WHEN [Year] IS NULL THEN 1 ELSE 0 END) AS Missing_Years,
    SUM(CASE WHEN [Quarter] IS NULL THEN 1 ELSE 0 END) AS Missing_Quarters,
    SUM(CASE WHEN [Month_Number] IS NULL THEN 1 ELSE 0 END) AS Missing_Month_Numbers,
    SUM(CASE WHEN [Month_Name] IS NULL THEN 1 ELSE 0 END) AS Missing_Month_Names,
    SUM(CASE WHEN [Year_Month] IS NULL THEN 1 ELSE 0 END) AS Missing_Year_Months,
    SUM(CASE WHEN [Week_Number] IS NULL THEN 1 ELSE 0 END) AS Missing_Week_Numbers,
    SUM(CASE WHEN [Day] IS NULL THEN 1 ELSE 0 END) AS Missing_Days,
    SUM(CASE WHEN [Day_Name] IS NULL THEN 1 ELSE 0 END) AS Missing_Day_Names,
    SUM(CASE WHEN Is_Weekend IS NULL THEN 1 ELSE 0 END) AS Missing_Weekend_Flags
FROM [Date];

    

USE Healthcare_Analytics;

GO

-- الهدف: حساب القيم أو الكيانات الفريدة وحساب الأعداد والإجماليات من جدول Dim_Locations.
SELECT
    COUNT(*) AS Total_Locations,
    COUNT(DISTINCT Location_ID) AS Unique_Location_IDs,
    COUNT(DISTINCT Governorate_ID) AS Total_Governorates,
    COUNT(DISTINCT City) AS Total_Cities,
    COUNT(DISTINCT District) AS Total_Districts,
    COUNT(DISTINCT Location_Type) AS Location_Types
FROM Dim_Locations;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Dim_Locations.
SELECT
    Governorate_ID,
    COUNT(*) AS Location_Count,
    COUNT(DISTINCT City) AS Cities_Count,
    COUNT(DISTINCT District) AS Districts_Count,
    COUNT(DISTINCT Location_Type) AS Location_Types_Count,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Location_Percentage
FROM Dim_Locations
GROUP BY Governorate_ID
ORDER BY Location_Count DESC;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Dim_Locations.
SELECT
    City,
    COUNT(*) AS Location_Count,
    COUNT(DISTINCT Governorate_ID) AS Governorates_Count,
    COUNT(DISTINCT District) AS Districts_Count,
    COUNT(DISTINCT Location_Type) AS Location_Types_Count
FROM Dim_Locations
GROUP BY City
ORDER BY Location_Count DESC;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Dim_Locations.
SELECT
    District,
    COUNT(*) AS Location_Count,
    COUNT(DISTINCT City) AS Cities_Count,
    COUNT(DISTINCT Governorate_ID) AS Governorates_Count
FROM Dim_Locations
GROUP BY District
ORDER BY Location_Count DESC;

-- الهدف: حساب النسب المئوية والتوزيع وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Dim_Locations.
SELECT
    Location_Type,
    COUNT(*) AS Location_Count,
    COUNT(DISTINCT Governorate_ID) AS Governorates_Count,
    COUNT(DISTINCT City) AS Cities_Count,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM Dim_Locations
GROUP BY Location_Type
ORDER BY Location_Count DESC;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Dim_Locations.
SELECT
    Governorate_ID,
    Location_Type,
    COUNT(*) AS Location_Count,
    COUNT(DISTINCT City) AS Cities_Count,
    COUNT(DISTINCT District) AS Districts_Count
FROM Dim_Locations
GROUP BY
    Governorate_ID,
    Location_Type
ORDER BY
    Governorate_ID,
    Location_Count DESC;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Dim_Locations.
SELECT
    Governorate_ID,
    City,
    COUNT(*) AS Location_Count,
    COUNT(DISTINCT District) AS Districts_Count,
    COUNT(DISTINCT Location_Type) AS Location_Types_Count
FROM Dim_Locations
GROUP BY
    Governorate_ID,
    City
ORDER BY
    Governorate_ID,
    Location_Count DESC;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Dim_Locations.
SELECT
    City,
    COUNT(DISTINCT Governorate_ID) AS Governorates_Count,
    COUNT(*) AS Location_Count
FROM Dim_Locations
GROUP BY City
HAVING COUNT(DISTINCT Governorate_ID) > 1
ORDER BY Governorates_Count DESC, City;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Dim_Locations.
SELECT
    District,
    COUNT(DISTINCT City) AS Cities_Count,
    COUNT(DISTINCT Governorate_ID) AS Governorates_Count,
    COUNT(*) AS Location_Count
FROM Dim_Locations
GROUP BY District
HAVING COUNT(DISTINCT City) > 1
ORDER BY Cities_Count DESC, District;

-- الهدف: فحص التكرارات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Dim_Locations.
SELECT
    Location_ID,
    COUNT(*) AS Duplicate_Count
FROM Dim_Locations
GROUP BY Location_ID
HAVING COUNT(*) > 1
ORDER BY Duplicate_Count DESC;

-- الهدف: فحص التكرارات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Dim_Locations.
SELECT
    Governorate_ID,
    City,
    District,
    Location_Type,
    COUNT(*) AS Duplicate_Count
FROM Dim_Locations
GROUP BY
    Governorate_ID,
    City,
    District,
    Location_Type
HAVING COUNT(*) > 1
ORDER BY Duplicate_Count DESC;

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب الأعداد والإجماليات من جدول Dim_Locations.
SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE
        WHEN Location_ID IS NULL OR LTRIM(RTRIM(Location_ID)) = ''
        THEN 1 ELSE 0
    END) AS Invalid_Location_IDs,

    SUM(CASE
        WHEN Governorate_ID IS NULL OR LTRIM(RTRIM(Governorate_ID)) = ''
        THEN 1 ELSE 0
    END) AS Invalid_Governorate_IDs,

    SUM(CASE
        WHEN City IS NULL OR LTRIM(RTRIM(City)) = ''
        THEN 1 ELSE 0
    END) AS Invalid_Cities,

    SUM(CASE
        WHEN District IS NULL OR LTRIM(RTRIM(District)) = ''
        THEN 1 ELSE 0
    END) AS Invalid_Districts,

    SUM(CASE
        WHEN Location_Type IS NULL OR LTRIM(RTRIM(Location_Type)) = ''
        THEN 1 ELSE 0
    END) AS Invalid_Location_Types,

    SUM(CASE
        WHEN Location_ID <> LTRIM(RTRIM(Location_ID))
        THEN 1 ELSE 0
    END) AS Location_ID_Extra_Spaces,

    SUM(CASE
        WHEN City <> LTRIM(RTRIM(City))
        THEN 1 ELSE 0
    END) AS City_Extra_Spaces,

    SUM(CASE
        WHEN District <> LTRIM(RTRIM(District))
        THEN 1 ELSE 0
    END) AS District_Extra_Spaces

FROM Dim_Locations;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Dim_Locations.
SELECT DISTINCT
    Location_Type
FROM Dim_Locations
ORDER BY Location_Type;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Dim_Locations.
SELECT
    Location_ID,
    Governorate_ID,
    City,
    District,
    Location_Type
FROM Dim_Locations
ORDER BY
    Governorate_ID,
    City,
    District;

USE Healthcare_Analytics;

GO

-- الهدف: حساب المتوسطات وحساب القيم أو الكيانات الفريدة من جدول Governorates.
SELECT
    COUNT(*) AS Total_Governorates,
    COUNT(DISTINCT Governorate_ID) AS Unique_Governorate_IDs,
    COUNT(DISTINCT Governorate_Name_Ar) AS Unique_Arabic_Names,
    COUNT(DISTINCT Governorate_Name_En) AS Unique_English_Names,
    COUNT(DISTINCT Region) AS Total_Regions,
    COUNT(DISTINCT Urban_Rural_Category) AS Urban_Rural_Categories,
    SUM(Population_Estimate) AS Total_Population_Estimate,
    AVG(CAST(Population_Estimate AS DECIMAL(20,2))) AS Average_Population
FROM Governorates;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Governorates.
SELECT
    Governorate_ID,
    Governorate_Name_Ar,
    Governorate_Name_En,
    Region,
    Population_Estimate,
    Population_Reference_Year,
    Urban_Rural_Category,
    DENSE_RANK() OVER (
        ORDER BY Population_Estimate DESC
    ) AS Population_Rank
FROM Governorates
ORDER BY Population_Estimate DESC;

-- الهدف: حساب المتوسطات واستخراج أقل وأعلى القيم من جدول Governorates.
SELECT
    Region,
    COUNT(*) AS Governorates_Count,
    SUM(Population_Estimate) AS Total_Population,
    AVG(CAST(Population_Estimate AS DECIMAL(20,2))) AS Average_Population,
    MIN(Population_Estimate) AS Min_Population,
    MAX(Population_Estimate) AS Max_Population,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Governorate_Percentage
FROM Governorates
GROUP BY Region
ORDER BY Total_Population DESC;

-- الهدف: حساب المتوسطات واستخراج أقل وأعلى القيم من جدول Governorates.
SELECT
    Urban_Rural_Category,
    COUNT(*) AS Governorates_Count,
    SUM(Population_Estimate) AS Total_Population,
    AVG(CAST(Population_Estimate AS DECIMAL(20,2))) AS Average_Population,
    MIN(Population_Estimate) AS Min_Population,
    MAX(Population_Estimate) AS Max_Population,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Governorate_Percentage
FROM Governorates
GROUP BY Urban_Rural_Category
ORDER BY Governorates_Count DESC;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Governorates.
SELECT
    Governorate_Name_Ar,
    Governorate_Name_En,
    Region,
    Population_Estimate,
    CAST(
        Population_Estimate * 100.0 /
        NULLIF(SUM(Population_Estimate) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS Population_Share_Percentage
FROM Governorates
ORDER BY Population_Estimate DESC;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Governorates.
SELECT
    Region,
    Governorate_Name_Ar,
    Population_Estimate,
    DENSE_RANK() OVER (
        PARTITION BY Region
        ORDER BY Population_Estimate DESC
    ) AS Rank_Within_Region
FROM Governorates
ORDER BY Region, Rank_Within_Region;

-- الهدف: حساب المتوسطات واستخراج أقل وأعلى القيم من جدول Governorates.
SELECT
    Population_Reference_Year,
    COUNT(*) AS Governorates_Count,
    MIN(Population_Estimate) AS Min_Population,
    MAX(Population_Estimate) AS Max_Population,
    AVG(CAST(Population_Estimate AS DECIMAL(20,2))) AS Average_Population,
    SUM(Population_Estimate) AS Total_Population
FROM Governorates
GROUP BY Population_Reference_Year
ORDER BY Population_Reference_Year;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Governorates.
SELECT
    G.Governorate_ID,
    G.Governorate_Name_Ar,
    G.Region,
    G.Population_Estimate,
    COUNT(L.Location_ID) AS Locations_Count,
    COUNT(DISTINCT L.City) AS Cities_Count,
    COUNT(DISTINCT L.District) AS Districts_Count,
    CAST(
        COUNT(L.Location_ID) * 100.0 /
        NULLIF(SUM(COUNT(L.Location_ID)) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS Location_Share_Percentage
FROM Governorates G
LEFT JOIN Dim_Locations L
    ON G.Governorate_ID = L.Governorate_ID
GROUP BY
    G.Governorate_ID,
    G.Governorate_Name_Ar,
    G.Region,
    G.Population_Estimate
ORDER BY Locations_Count DESC;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Governorates.
SELECT
    G.Governorate_ID,
    G.Governorate_Name_Ar,
    G.Population_Estimate,
    COUNT(L.Location_ID) AS Locations_Count,
    CAST(
        G.Population_Estimate * 1.0 /
        NULLIF(COUNT(L.Location_ID), 0)
        AS DECIMAL(20,2)
    ) AS Population_Per_Location
FROM Governorates G
LEFT JOIN Dim_Locations L
    ON G.Governorate_ID = L.Governorate_ID
GROUP BY
    G.Governorate_ID,
    G.Governorate_Name_Ar,
    G.Population_Estimate
ORDER BY Population_Per_Location DESC;

-- الهدف: ربط البيانات بين الجداول وعرض السجلات المرتبطة من جدول Governorates.
SELECT
    G.Governorate_ID,
    G.Governorate_Name_Ar,
    G.Governorate_Name_En
FROM Governorates G
LEFT JOIN Dim_Locations L
    ON G.Governorate_ID = L.Governorate_ID
WHERE L.Location_ID IS NULL;

-- الهدف: ربط البيانات بين الجداول وعرض السجلات المرتبطة من جدول Dim_Locations.
SELECT
    L.Location_ID,
    L.Governorate_ID,
    L.City,
    L.District
FROM Dim_Locations L
LEFT JOIN Governorates G
    ON L.Governorate_ID = G.Governorate_ID
WHERE G.Governorate_ID IS NULL;

-- الهدف: فحص التكرارات من جدول Governorates.
SELECT
    Governorate_ID,
    COUNT(*) AS Duplicate_Count
FROM Governorates
GROUP BY Governorate_ID
HAVING COUNT(*) > 1;

-- الهدف: فحص التكرارات من جدول Governorates.
SELECT
    Governorate_Name_Ar,
    Governorate_Name_En,
    COUNT(*) AS Duplicate_Count
FROM Governorates
GROUP BY
    Governorate_Name_Ar,
    Governorate_Name_En
HAVING COUNT(*) > 1;

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب الأعداد والإجماليات من جدول Governorates.
SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE WHEN Governorate_ID IS NULL
        OR LTRIM(RTRIM(Governorate_ID)) = ''
        THEN 1 ELSE 0 END) AS Invalid_IDs,

    SUM(CASE WHEN Governorate_Name_Ar IS NULL
        OR LTRIM(RTRIM(Governorate_Name_Ar)) = ''
        THEN 1 ELSE 0 END) AS Invalid_Arabic_Names,

    SUM(CASE WHEN Governorate_Name_En IS NULL
        OR LTRIM(RTRIM(Governorate_Name_En)) = ''
        THEN 1 ELSE 0 END) AS Invalid_English_Names,

    SUM(CASE WHEN Region IS NULL
        OR LTRIM(RTRIM(Region)) = ''
        THEN 1 ELSE 0 END) AS Invalid_Regions,

    SUM(CASE WHEN Population_Estimate <= 0
        THEN 1 ELSE 0 END) AS Invalid_Population,

    SUM(CASE WHEN Population_Reference_Year <= 0
        THEN 1 ELSE 0 END) AS Invalid_Reference_Years,

    SUM(CASE WHEN Urban_Rural_Category IS NULL
        OR LTRIM(RTRIM(Urban_Rural_Category)) = ''
        THEN 1 ELSE 0 END) AS Invalid_Categories

FROM Governorates;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Governorates.
SELECT DISTINCT
    Region,
    Urban_Rural_Category
FROM Governorates
ORDER BY Region, Urban_Rural_Category;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Governorates.
SELECT
    Governorate_ID,
    Governorate_Name_Ar,
    Governorate_Name_En,
    Region,
    Population_Estimate,
    Population_Reference_Year,
    Urban_Rural_Category
FROM Governorates
ORDER BY Governorate_ID;

USE Healthcare_Analytics;

GO

-- الهدف: حساب القيم أو الكيانات الفريدة وحساب الأعداد والإجماليات من جدول Insurance.
SELECT
    COUNT(*) AS Total_Insurance_Plans,
    COUNT(DISTINCT Insurance_ID) AS Unique_Insurance_IDs,
    COUNT(DISTINCT Insurance_Name) AS Unique_Insurance_Names,
    COUNT(DISTINCT Insurance_Type) AS Insurance_Types,
    COUNT(DISTINCT Plan_Category) AS Plan_Categories,
    COUNT(DISTINCT Coverage_Percent) AS Different_Coverage_Percentages,
    SUM(CASE WHEN Active_Flag = 1 THEN 1 ELSE 0 END) AS Active_Plans,
    SUM(CASE WHEN Active_Flag = 0 THEN 1 ELSE 0 END) AS Inactive_Plans
FROM dbo.Insurance;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Insurance.
SELECT
    Insurance_ID,
    Insurance_Name,
    Insurance_Type,
    Plan_Category,
    Coverage_Percent,
    Active_Flag
FROM dbo.Insurance
ORDER BY Coverage_Percent DESC;

-- الهدف: حساب المتوسطات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Insurance.
SELECT
    Insurance_Type,
    COUNT(*) AS Plans_Count,
    AVG(Coverage_Percent) AS Average_Coverage,
    MIN(Coverage_Percent) AS Minimum_Coverage,
    MAX(Coverage_Percent) AS Maximum_Coverage,
    SUM(CASE WHEN Active_Flag = 1 THEN 1 ELSE 0 END) AS Active_Plans,
    SUM(CASE WHEN Active_Flag = 0 THEN 1 ELSE 0 END) AS Inactive_Plans
FROM dbo.Insurance
GROUP BY Insurance_Type
ORDER BY Plans_Count DESC;

-- الهدف: حساب المتوسطات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Insurance.
SELECT
    Plan_Category,
    COUNT(*) AS Plans_Count,
    AVG(Coverage_Percent) AS Average_Coverage,
    MIN(Coverage_Percent) AS Minimum_Coverage,
    MAX(Coverage_Percent) AS Maximum_Coverage,
    SUM(CASE WHEN Active_Flag = 1 THEN 1 ELSE 0 END) AS Active_Plans
FROM dbo.Insurance
GROUP BY Plan_Category
ORDER BY Plans_Count DESC;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Insurance.
SELECT
    Coverage_Percent,
    COUNT(*) AS Plans_Count,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Plans_Percentage,
    SUM(CASE WHEN Active_Flag = 1 THEN 1 ELSE 0 END) AS Active_Plans
FROM dbo.Insurance
GROUP BY Coverage_Percent
ORDER BY Coverage_Percent DESC;

-- الهدف: حساب المتوسطات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Insurance.
SELECT
    CASE
        WHEN Coverage_Percent = 100 THEN 'Full Coverage'
        WHEN Coverage_Percent >= 75 THEN 'High Coverage'
        WHEN Coverage_Percent >= 50 THEN 'Medium Coverage'
        WHEN Coverage_Percent > 0 THEN 'Low Coverage'
        ELSE 'No Coverage'
    END AS Coverage_Level,
    COUNT(*) AS Plans_Count,
    AVG(Coverage_Percent) AS Average_Coverage,
    SUM(CASE WHEN Active_Flag = 1 THEN 1 ELSE 0 END) AS Active_Plans
FROM dbo.Insurance
GROUP BY
    CASE
        WHEN Coverage_Percent = 100 THEN 'Full Coverage'
        WHEN Coverage_Percent >= 75 THEN 'High Coverage'
        WHEN Coverage_Percent >= 50 THEN 'Medium Coverage'
        WHEN Coverage_Percent > 0 THEN 'Low Coverage'
        ELSE 'No Coverage'
    END
ORDER BY Average_Coverage DESC;

-- الهدف: حساب المتوسطات من جدول Insurance.
SELECT
    CASE
        WHEN Active_Flag = 1 THEN 'Active'
        ELSE 'Inactive'
    END AS Plan_Status,
    COUNT(*) AS Plans_Count,
    AVG(Coverage_Percent) AS Average_Coverage,
    MIN(Coverage_Percent) AS Minimum_Coverage,
    MAX(Coverage_Percent) AS Maximum_Coverage
FROM dbo.Insurance
GROUP BY Active_Flag;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Insurance.
SELECT
    I.Insurance_ID,
    I.Insurance_Name,
    I.Insurance_Type,
    I.Plan_Category,
    I.Coverage_Percent,
    I.Active_Flag,
    COUNT(PI.Patient_Insurance_ID) AS Insurance_Records,
    COUNT(DISTINCT PI.Patient_ID) AS Unique_Patients
FROM dbo.Insurance I
LEFT JOIN dbo.Patient_Insurance PI
    ON I.Insurance_ID = PI.Insurance_ID
GROUP BY
    I.Insurance_ID,
    I.Insurance_Name,
    I.Insurance_Type,
    I.Plan_Category,
    I.Coverage_Percent,
    I.Active_Flag
ORDER BY Unique_Patients DESC;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Insurance.
SELECT
    I.Insurance_Name,
    I.Insurance_Type,
    PI.Member_Status,
    COUNT(*) AS Membership_Records,
    COUNT(DISTINCT PI.Patient_ID) AS Unique_Patients
FROM dbo.Insurance I
INNER JOIN dbo.Patient_Insurance PI
    ON I.Insurance_ID = PI.Insurance_ID
GROUP BY
    I.Insurance_Name,
    I.Insurance_Type,
    PI.Member_Status
ORDER BY I.Insurance_Name, Membership_Records DESC;

-- الهدف: حساب القيم أو الكيانات الفريدة من جدول Insurance.
SELECT
    CASE
        WHEN I.Active_Flag = 1 THEN 'Active Plan'
        ELSE 'Inactive Plan'
    END AS Plan_Status,
    COUNT(DISTINCT I.Insurance_ID) AS Plans_Count,
    COUNT(PI.Patient_Insurance_ID) AS Membership_Records,
    COUNT(DISTINCT PI.Patient_ID) AS Unique_Patients
FROM dbo.Insurance I
LEFT JOIN dbo.Patient_Insurance PI
    ON I.Insurance_ID = PI.Insurance_ID
GROUP BY I.Active_Flag;

-- الهدف: حساب القيم أو الكيانات الفريدة وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Insurance.
SELECT
    I.Insurance_ID,
    I.Insurance_Name,
    I.Coverage_Percent,
    COUNT(DISTINCT PI.Patient_ID) AS Unique_Patients,
    COUNT(PI.Patient_Insurance_ID) AS Membership_Records
FROM dbo.Insurance I
LEFT JOIN dbo.Patient_Insurance PI
    ON I.Insurance_ID = PI.Insurance_ID
GROUP BY
    I.Insurance_ID,
    I.Insurance_Name,
    I.Coverage_Percent
ORDER BY Unique_Patients DESC;

-- الهدف: ربط البيانات بين الجداول وعرض السجلات المرتبطة من جدول Insurance.
SELECT
    I.Insurance_ID,
    I.Insurance_Name,
    I.Insurance_Type,
    I.Plan_Category
FROM dbo.Insurance I
LEFT JOIN dbo.Patient_Insurance PI
    ON I.Insurance_ID = PI.Insurance_ID
WHERE PI.Patient_Insurance_ID IS NULL;

-- الهدف: حساب القيم أو الكيانات الفريدة من جدول Insurance.
SELECT
    I.Insurance_ID,
    I.Insurance_Name,
    I.Active_Flag,
    COUNT(PI.Patient_Insurance_ID) AS Membership_Records,
    COUNT(DISTINCT PI.Patient_ID) AS Unique_Patients
FROM dbo.Insurance I
INNER JOIN dbo.Patient_Insurance PI
    ON I.Insurance_ID = PI.Insurance_ID
WHERE I.Active_Flag = 0
GROUP BY
    I.Insurance_ID,
    I.Insurance_Name,
    I.Active_Flag;

-- الهدف: فحص التكرارات من جدول Insurance.
SELECT
    Insurance_ID,
    COUNT(*) AS Duplicate_Count
FROM dbo.Insurance
GROUP BY Insurance_ID
HAVING COUNT(*) > 1;

-- الهدف: فحص التكرارات من جدول Insurance.
SELECT
    Insurance_Name,
    COUNT(*) AS Duplicate_Count
FROM dbo.Insurance
GROUP BY Insurance_Name
HAVING COUNT(*) > 1;

-- الهدف: عرض وفحص بيانات الجدول من جدول Insurance.
SELECT
    Insurance_ID,
    Insurance_Name,
    Coverage_Percent
FROM dbo.Insurance
WHERE Coverage_Percent < 0
   OR Coverage_Percent > 100;

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب الأعداد والإجماليات من جدول Insurance.
SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE WHEN Insurance_ID IS NULL
        OR LTRIM(RTRIM(Insurance_ID)) = ''
        THEN 1 ELSE 0 END) AS Invalid_Insurance_IDs,

    SUM(CASE WHEN Insurance_Name IS NULL
        OR LTRIM(RTRIM(Insurance_Name)) = ''
        THEN 1 ELSE 0 END) AS Invalid_Insurance_Names,

    SUM(CASE WHEN Insurance_Type IS NULL
        OR LTRIM(RTRIM(Insurance_Type)) = ''
        THEN 1 ELSE 0 END) AS Invalid_Insurance_Types,

    SUM(CASE WHEN Plan_Category IS NULL
        OR LTRIM(RTRIM(Plan_Category)) = ''
        THEN 1 ELSE 0 END) AS Invalid_Plan_Categories,

    SUM(CASE WHEN Coverage_Percent IS NULL
        THEN 1 ELSE 0 END) AS Missing_Coverage,

    SUM(CASE WHEN Active_Flag IS NULL
        THEN 1 ELSE 0 END) AS Missing_Active_Flags

FROM dbo.Insurance;

-- الهدف: تلخيص البيانات حسب الأبعاد المحددة من جدول Patient_Insurance.
SELECT
    PI.Insurance_ID,
    COUNT(*) AS Membership_Records
FROM dbo.Patient_Insurance PI
LEFT JOIN dbo.Insurance I
    ON PI.Insurance_ID = I.Insurance_ID
WHERE I.Insurance_ID IS NULL
GROUP BY PI.Insurance_ID;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Insurance.
SELECT DISTINCT
    Insurance_Type,
    Plan_Category
FROM dbo.Insurance
ORDER BY Insurance_Type, Plan_Category;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Insurance.
SELECT
    Insurance_ID,
    Insurance_Name,
    Insurance_Type,
    Coverage_Percent,
    Plan_Category,
    Active_Flag
FROM dbo.Insurance
ORDER BY Insurance_ID;

USE Healthcare_Analytics;

GO

-- الهدف: حساب القيم أو الكيانات الفريدة وحساب الأعداد والإجماليات من جدول Lab_Tests.
SELECT
    COUNT(*) AS Total_Tests,
    COUNT(DISTINCT Test_ID) AS Unique_Test_IDs,
    COUNT(DISTINCT Test_Name) AS Unique_Test_Names,
    COUNT(DISTINCT Test_Category) AS Test_Categories,
    COUNT(DISTINCT Default_Unit) AS Default_Units,
    COUNT(DISTINCT Result_Type) AS Result_Types
FROM dbo.Lab_Tests;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Lab_Tests.
SELECT
    Test_ID,
    Test_Name,
    Test_Category,
    Default_Unit,
    Result_Type,
    Description
FROM dbo.Lab_Tests
ORDER BY Test_Category, Test_Name;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Lab_Tests.
SELECT
    Test_Category,
    COUNT(*) AS Tests_Count,
    COUNT(DISTINCT Default_Unit) AS Different_Units,
    COUNT(DISTINCT Result_Type) AS Different_Result_Types
FROM dbo.Lab_Tests
GROUP BY Test_Category
ORDER BY Tests_Count DESC;

-- الهدف: حساب النسب المئوية والتوزيع وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Lab_Tests.
SELECT
    Result_Type,
    COUNT(*) AS Tests_Count,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage
FROM dbo.Lab_Tests
GROUP BY Result_Type
ORDER BY Tests_Count DESC;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Lab_Tests.
SELECT
    Default_Unit,
    COUNT(*) AS Tests_Count,
    COUNT(DISTINCT Test_Category) AS Categories_Count,
    COUNT(DISTINCT Result_Type) AS Result_Types_Count
FROM dbo.Lab_Tests
GROUP BY Default_Unit
ORDER BY Tests_Count DESC;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Lab_Tests.
SELECT
    Test_Category,
    Result_Type,
    COUNT(*) AS Tests_Count
FROM dbo.Lab_Tests
GROUP BY
    Test_Category,
    Result_Type
ORDER BY
    Test_Category,
    Tests_Count DESC;

-- الهدف: حساب القيم أو الكيانات الفريدة وحساب الأعداد والإجماليات من جدول Lab_Tests.
SELECT
    T.Test_ID,
    T.Test_Name,
    T.Test_Category,
    T.Default_Unit,
    T.Result_Type,
    COUNT(L.Lab_Order_ID) AS Total_Orders,
    COUNT(DISTINCT L.Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT L.Visit_ID) AS Unique_Visits
FROM dbo.Lab_Tests T
LEFT JOIN dbo.Lab_Orders L
    ON T.Test_ID = L.Test_ID
GROUP BY
    T.Test_ID,
    T.Test_Name,
    T.Test_Category,
    T.Default_Unit,
    T.Result_Type
ORDER BY Total_Orders DESC;

-- الهدف: حساب الأعداد والإجماليات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Lab_Tests.
SELECT
    T.Test_ID,
    T.Test_Name,
    COUNT(L.Lab_Order_ID) AS Total_Orders,
    DENSE_RANK() OVER (
        ORDER BY COUNT(L.Lab_Order_ID) DESC
    ) AS Order_Rank
FROM dbo.Lab_Tests T
LEFT JOIN dbo.Lab_Orders L
    ON T.Test_ID = L.Test_ID
GROUP BY
    T.Test_ID,
    T.Test_Name
ORDER BY Total_Orders DESC;

-- الهدف: حساب القيم أو الكيانات الفريدة وحساب الأعداد والإجماليات من جدول Lab_Tests.
SELECT
    T.Test_Category,
    COUNT(L.Lab_Order_ID) AS Total_Orders,
    COUNT(DISTINCT L.Patient_ID) AS Unique_Patients,
    COUNT(DISTINCT L.Visit_ID) AS Unique_Visits,
    COUNT(DISTINCT T.Test_ID) AS Tests_Count
FROM dbo.Lab_Tests T
LEFT JOIN dbo.Lab_Orders L
    ON T.Test_ID = L.Test_ID
GROUP BY T.Test_Category
ORDER BY Total_Orders DESC;

-- الهدف: حساب الأعداد والإجماليات وترتيب النتائج وتحديد الأعلى أو الأقل من جدول Lab_Tests.
SELECT
    T.Result_Type,
    COUNT(L.Lab_Order_ID) AS Total_Orders,
    COUNT(DISTINCT T.Test_ID) AS Tests_Count
FROM dbo.Lab_Tests T
LEFT JOIN dbo.Lab_Orders L
    ON T.Test_ID = L.Test_ID
GROUP BY T.Result_Type
ORDER BY Total_Orders DESC;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Lab_Tests.
SELECT
    T.Test_Name,
    T.Test_Category,
    L.Order_Status,
    COUNT(*) AS Orders_Count
FROM dbo.Lab_Tests T
INNER JOIN dbo.Lab_Orders L
    ON T.Test_ID = L.Test_ID
GROUP BY
    T.Test_Name,
    T.Test_Category,
    L.Order_Status
ORDER BY T.Test_Name, Orders_Count DESC;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Lab_Tests.
SELECT
    T.Test_Name,
    T.Test_Category,
    L.Priority,
    COUNT(*) AS Orders_Count
FROM dbo.Lab_Tests T
INNER JOIN dbo.Lab_Orders L
    ON T.Test_ID = L.Test_ID
GROUP BY
    T.Test_Name,
    T.Test_Category,
    L.Priority
ORDER BY T.Test_Name, Orders_Count DESC;

-- الهدف: ربط البيانات بين الجداول وعرض السجلات المرتبطة من جدول Lab_Tests.
SELECT
    T.Test_ID,
    T.Test_Name,
    T.Test_Category
FROM dbo.Lab_Tests T
LEFT JOIN dbo.Lab_Orders L
    ON T.Test_ID = L.Test_ID
WHERE L.Lab_Order_ID IS NULL;

-- الهدف: تلخيص البيانات حسب الأبعاد المحددة من جدول Lab_Orders.
SELECT
    L.Test_ID,
    COUNT(*) AS Orders_Count
FROM dbo.Lab_Orders L
LEFT JOIN dbo.Lab_Tests T
    ON L.Test_ID = T.Test_ID
WHERE T.Test_ID IS NULL
GROUP BY L.Test_ID;

-- الهدف: فحص التكرارات من جدول Lab_Tests.
SELECT
    Test_ID,
    COUNT(*) AS Duplicate_Count
FROM dbo.Lab_Tests
GROUP BY Test_ID
HAVING COUNT(*) > 1;

-- الهدف: فحص التكرارات من جدول Lab_Tests.
SELECT
    Test_Name,
    COUNT(*) AS Duplicate_Count
FROM dbo.Lab_Tests
GROUP BY Test_Name
HAVING COUNT(*) > 1;

-- الهدف: فحص القيم المفقودة أو غير الصالحة وحساب الأعداد والإجماليات من جدول Lab_Tests.
SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE WHEN Test_ID IS NULL
        OR LTRIM(RTRIM(Test_ID)) = ''
        THEN 1 ELSE 0 END) AS Invalid_Test_IDs,

    SUM(CASE WHEN Test_Name IS NULL
        OR LTRIM(RTRIM(Test_Name)) = ''
        THEN 1 ELSE 0 END) AS Invalid_Test_Names,

    SUM(CASE WHEN Test_Category IS NULL
        OR LTRIM(RTRIM(Test_Category)) = ''
        THEN 1 ELSE 0 END) AS Invalid_Categories,

    SUM(CASE WHEN Default_Unit IS NULL
        OR LTRIM(RTRIM(Default_Unit)) = ''
        THEN 1 ELSE 0 END) AS Invalid_Units,

    SUM(CASE WHEN Result_Type IS NULL
        OR LTRIM(RTRIM(Result_Type)) = ''
        THEN 1 ELSE 0 END) AS Invalid_Result_Types,

    SUM(CASE WHEN Description IS NULL
        OR LTRIM(RTRIM(Description)) = ''
        THEN 1 ELSE 0 END) AS Invalid_Descriptions

FROM dbo.Lab_Tests;

-- الهدف: عرض وفحص بيانات الجدول من جدول Lab_Tests.
SELECT
    Test_ID,
    Test_Name,
    Test_Category,
    Default_Unit,
    Result_Type
FROM dbo.Lab_Tests
WHERE
    Test_ID <> LTRIM(RTRIM(Test_ID))
    OR Test_Name <> LTRIM(RTRIM(Test_Name))
    OR Test_Category <> LTRIM(RTRIM(Test_Category))
    OR Default_Unit <> LTRIM(RTRIM(Default_Unit))
    OR Result_Type <> LTRIM(RTRIM(Result_Type));

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Lab_Tests.
SELECT DISTINCT
    Test_Category,
    Default_Unit,
    Result_Type
FROM dbo.Lab_Tests
ORDER BY
    Test_Category,
    Result_Type,
    Default_Unit;

-- الهدف: ترتيب النتائج وتحديد الأعلى أو الأقل من جدول Lab_Tests.
SELECT
    Test_ID,
    Test_Name,
    Test_Category,
    Default_Unit,
    Result_Type,
    Description
FROM dbo.Lab_Tests
ORDER BY Test_ID;

