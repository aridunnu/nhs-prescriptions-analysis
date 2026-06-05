

CREATE DATABASE PrescriptionsDB;
USE PrescriptionsDB;


--Create primary key for Prescriptions Summary table
ALTER TABLE [Prescriptions Summary]
ADD PrescriptionsSummaryID INT IDENTITY(1,1) PRIMARY KEY; 


select * from [Prescriptions Summary]
select * from Prescriptions 
select * from Drugs
Select * from Medical_Practice

---Create Foreign keys
---This links Prescriptions table  to Medical_Practice table.
ALTER TABLE Prescriptions
ADD CONSTRAINT FK_Prescriptions_Medical_Practice
FOREIGN KEY (PRACTICE_CODE) 
REFERENCES Medical_Practice(PRACTICE_CODE);

---This links Precriptions table to Drugs table
ALTER TABLE Prescriptions
ADD CONSTRAINT FK_Prescriptions_Drugs
FOREIGN KEY (BNF_CODE)
REFERENCES Drugs(BNF_CODE);

---This links the Prescriptions Summary table to the Medical_Practice table
ALTER TABLE [Prescriptions Summary]
ADD CONSTRAINT FK_PrescriptionsSummary_Medical_Practice
FOREIGN KEY (PRACTICE_CODE)
REFERENCES Medical_Practice(PRACTICE_CODE);


---Task 2:Query that returns details of all drugs in tablet or capsule form

SELECT * FROM Drugs
Where BNF_DESCRIPTION LIKE '%tablets%' 
OR BNF_DESCRIPTION LIKE '%capsules%';


---Task 3:Write  aquery that returns the total quantity for each of prescriptions

SELECT p.PRESCRIPTION_CODE,
p.PRACTICE_CODE,
p.BNF_CODE,
d.CHEMICAL_SUBSTANCE_BNF_DESCR,
d.BNF_DESCRIPTION,
p.QUANTITY,
p.ITEMS,
ROUND(p.QUANTITY * p.ITEMS, 0) AS TOTAL_QUANTITY
FROM Prescriptions p
JOIN Drugs d ON p.BNF_CODE = d.BNF_CODE;


---Task 4:Write a query that returns distinct most prescribed 
---chemical substance per month

SELECT
ps.REPORT_MONTH,
d.CHEMICAL_SUBSTANCE_BNF_DESCR,
COUNT(*) AS PrescriptionCount
FROM [Prescriptions Summary] ps
JOIN Prescriptions p ON ps.PRACTICE_CODE = p.PRACTICE_CODE
JOIN Drugs d ON p.BNF_CODE = d.BNF_CODE
GROUP BY ps.REPORT_MONTH, d.CHEMICAL_SUBSTANCE_BNF_DESCR
HAVING COUNT(*) = (
	SELECT MAX(SubCount)
	FROM (
		SELECT COUNT(*) AS SubCount
		FROM [Prescriptions Summary] ps2
		JOIN Prescriptions p2 ON ps2.PRACTICE_CODE = p2.PRACTICE_CODE
		JOIN Drugs d2 ON p2.BNF_CODE = d2.BNF_CODE
		WHERE ps2.REPORT_MONTH = ps.REPORT_MONTH
		GROUP BY d2.CHEMICAL_SUBSTANCE_BNF_DESCR
	)AS SubQuery
)
ORDER BY ps.REPORT_MONTH;

---Task 5: Number of prescriptions per BNF chapter, average cost,
---minimum and maximum precription costs

SELECT d.BNF_CHAPTER_PLUS_CODE,
COUNT(*) AS NumberofPrescriptions,
CAST(ROUND(AVG(p.ACTUAL_COST), 2) AS decimal(10, 2)) AS AverageCost,
MIN(P.ACTUAL_COST) AS MinimumCost,
MAX(P.ACTUAL_COST) AS MaximumCost

FROM Prescriptions p
JOIN Drugs d ON p.BNF_CODE = d.BNF_CODE
GROUP BY d.BNF_CHAPTER_PLUS_CODE
ORDER BY NumberofPrescriptions DESC;


---Task 6:Write a query that returns the most expensive prescription per practice

SELECT mp.PRACTICE_CODE,
mp.PRACTICE_NAME,
MAX(p.ACTUAL_COST) AS MostExpensivePrescription
FROM Medical_Practice mp
JOIN Prescriptions p ON mp.PRACTICE_CODE =p.PRACTICE_CODE
GROUP BY mp.PRACTICE_CODE, mp.PRACTICE_NAME
HAVING MAX(p.ACTUAL_COST) > 4000
ORDER BY MostExpensivePrescription DESC;

---TASK 7 QUERY 1:Practices most prescribed category of drugs, 


SELECT mp.PRACTICE_CODE,
mp.PRACTICE_NAME,
d.BNF_CHAPTER_PLUS_CODE AS Specialization,
COUNT(*) AS PrescriptionCount
FROM Medical_Practice mp
JOIN Prescriptions p ON mp.PRACTICE_CODE = p.PRACTICE_CODE
JOIN Drugs d ON p.BNF_CODE = d.BNF_CODE
WHERE  mp.PRACTICE_CODE IN (
	SELECT DISTINCT PRACTICE_CODE
	FROM Prescriptions
)
	
GROUP BY mp.PRACTICE_CODE, mp.PRACTICE_NAME, d.BNF_CHAPTER_PLUS_CODE
HAVING COUNT(*) =(
	SELECT MAX(SubCount)
	FROM (
	SELECT COUNT(*) AS SubCount
	FROM Prescriptions p2
	JOIN Drugs d2 ON p2.BNF_CODE = d2.BNF_CODE
	WHERE p2.PRACTICE_CODE = mp.PRACTICE_CODE
	GROUP BY d2.BNF_CHAPTER_PLUS_CODE
	) AS SubQuery
)
ORDER By mp.PRACTICE_CODE; 

--TASK 7 QUERY 2: Show most prescribed drugs to support bulk purchasing decision

SELECT d.BNF_CODE,
d.CHEMICAL_SUBSTANCE_BNF_DESCR,
d.BNF_Description,
SUM(p.ITEMS) AS TotalItemsPrescribed,
SUM(ROUND(p.QUANTITY * p.ITEMS, 0)) AS TotalQuantityPrescribed,
COUNT(*) AS NumberOfPrescriptions

FROM Drugs d

JOIN Prescriptions p ON d.BNF_CODE = P.BNF_CODE
GROUP BY d.BNF_CODE, d.CHEMICAL_SUBSTANCE_BNF_DESCR, d.BNF_DESCRIPTION
HAVING SUM(p.ITEMS)> 100
ORDER BY TotalQuantityPrescribed DESC;

---TASK 7 QUERY 3: Report errors or unusual cases
---Identify prescriptions with unusually high quantity

SELECT
    p.PRESCRIPTION_CODE,
    p.PRACTICE_CODE,
    mp.PRACTICE_NAME,
    d.BNF_DESCRIPTION,
    p.QUANTITY,
    p.ITEMS,
    ROUND(p.QUANTITY * p.ITEMS, 0) AS TotalQuantity
FROM Prescriptions p
JOIN Medical_Practice mp ON p.PRACTICE_CODE = mp.PRACTICE_CODE
JOIN Drugs d ON p.BNF_CODE = d.BNF_CODE
WHERE ROUND(p.QUANTITY * p.ITEMS, 0) > (
    SELECT AVG(QUANTITY * ITEMS) + (2 * STDEV(QUANTITY * ITEMS))
    FROM Prescriptions
)
ORDER BY TotalQuantity DESC;





---TASK 7 QUERY 4: Comparing Current With Previous
---Compares precription costs
SELECT
    ps.REPORT_MONTH,
    COUNT(*) AS TotalPrescriptions,
    SUM(ps.TOTAL_COST) AS TotalCost,
   CAST( ROUND(AVG(ps.TOTAL_COST), 2) AS decimal(10,2)) AS AverageCost,
    MAX(ps.TOTAL_COST) AS MaxCost,
    MIN(ps.TOTAL_COST) AS MinCost,
    SUM(ps.TOTAL_ITEMS) AS TotalItems
FROM [Prescriptions Summary] ps
GROUP BY ps.REPORT_MONTH
ORDER BY 
    CASE ps.REPORT_MONTH
        WHEN 'January'   THEN 1
        WHEN 'February'  THEN 2
        WHEN 'March'     THEN 3
        WHEN 'April'     THEN 4
        WHEN 'May'       THEN 5
        WHEN 'June'      THEN 6
        WHEN 'July'      THEN 7
        WHEN 'August'    THEN 8
        WHEN 'September' THEN 9
        WHEN 'October'   THEN 10
        WHEN 'November'  THEN 11
        WHEN 'December'  THEN 12
    END;



---Backup the database
BACKUP DATABASE PrescriptionsDB
TO DISK = 'C:\temp\00785442_sql and bak files\00785442_task2.bak'
WITH FORMAT, COMPRESSION,
NAME = 'PrescriptionsDB Backup';



    