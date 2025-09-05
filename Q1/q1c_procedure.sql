-- q1_procedure.sql
-- Stored Procedure for Q1c (with both pass% and fail%)

USE admissions;
DELIMITER $$

DROP PROCEDURE IF EXISTS summarize_student$$
CREATE PROCEDURE summarize_student(IN p_student_id VARCHAR(30))
BEGIN
  -- Student info
  DROP TEMPORARY TABLE IF EXISTS _student_info;
  CREATE TEMPORARY TABLE _student_info AS
  SELECT StudentID, FirstName, LastName, Gender, Age, City
  FROM masters_raw
  WHERE StudentID = p_student_id
  LIMIT 1;

  -- Student stage performance
  DROP TEMPORARY TABLE IF EXISTS _student_stage;
  CREATE TEMPORARY TABLE _student_stage AS
  SELECT
    StudentID,
    MAX(CASE WHEN Stage='Technical Entrance Test' THEN Status END) AS technical_status,
    MAX(CASE WHEN Stage='IQ Test' THEN Status END) AS iq_status,
    MAX(CASE WHEN Stage='Descriptive Exam' THEN Status END) AS descriptive_status,
    MAX(CASE WHEN Stage='Face-to-Face Interview' THEN Status END) AS interview_status,
    MAX(CASE WHEN Stage='Technical Entrance Test' THEN ExamDateTime END) AS t_tech,
    MAX(CASE WHEN Stage='IQ Test' THEN ExamDateTime END) AS t_iq,
    MAX(CASE WHEN Stage='Descriptive Exam' THEN ExamDateTime END) AS t_descriptive,
    MAX(CASE WHEN Stage='Face-to-Face Interview' THEN ExamDateTime END) AS t_interview
  FROM masters_raw
  WHERE StudentID = p_student_id
  GROUP BY StudentID;

  -- Output student’s own performance
  SELECT * FROM _student_info JOIN _student_stage USING (StudentID);

  -- Enriched dataset for peers
  DROP TEMPORARY TABLE IF EXISTS _enriched;
  CREATE TEMPORARY TABLE _enriched AS
  SELECT
    StudentID, Stage, Status, Gender, City, Age,
    CASE WHEN Age BETWEEN 18 AND 20 THEN '18-20'
         WHEN Age BETWEEN 21 AND 23 THEN '21-23'
         WHEN Age BETWEEN 24 AND 25 THEN '24-25'
         ELSE 'unknown' END AS age_band
  FROM masters_raw;

  -- Peer pass/fail rates: Gender
  SELECT 'Gender' AS dimension, Stage, Gender AS group_value,
         ROUND(100.0 * SUM(Status='Pass') / COUNT(*),2) AS pass_percentage,
         ROUND(100.0 * SUM(Status='Fail') / COUNT(*),2) AS fail_percentage,
         COUNT(*) AS total_students
  FROM _enriched
  WHERE StudentID <> p_student_id
  GROUP BY Stage, Gender
  ORDER BY Stage, Gender;

  -- Peer pass/fail rates: City
  SELECT 'City' AS dimension, Stage, City AS group_value,
         ROUND(100.0 * SUM(Status='Pass') / COUNT(*),2) AS pass_percentage,
         ROUND(100.0 * SUM(Status='Fail') / COUNT(*),2) AS fail_percentage,
         COUNT(*) AS total_students
  FROM _enriched
  WHERE StudentID <> p_student_id
  GROUP BY Stage, City
  ORDER BY Stage, City;

  -- Peer pass/fail rates: Age Band
  SELECT 'Age_Band' AS dimension, Stage, age_band AS group_value,
         ROUND(100.0 * SUM(Status='Pass') / COUNT(*),2) AS pass_percentage,
         ROUND(100.0 * SUM(Status='Fail') / COUNT(*),2) AS fail_percentage,
         COUNT(*) AS total_students
  FROM _enriched
  WHERE StudentID <> p_student_id
  GROUP BY Stage, age_band
  ORDER BY Stage, age_band;

END$$
DELIMITER ;