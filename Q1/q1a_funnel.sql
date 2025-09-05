-- q1a_funnel.sql
-- Admission Funnel: single SQL query with subquery pivot

USE admissions;

SELECT 'Technical Entrance Test' AS stage_name,
       COUNT(*) AS num_students,
       ROUND(AVG(TIMESTAMPDIFF(HOUR, t_tech, t_iq)),2) AS avg_hours_to_next_stage
FROM (
    SELECT StudentID,
           MAX(CASE WHEN Stage = 'Technical Entrance Test' THEN ExamDateTime END) AS t_tech,
           MAX(CASE WHEN Stage = 'IQ Test' THEN ExamDateTime END) AS t_iq
    FROM masters_raw
    GROUP BY StudentID
) AS s
WHERE t_tech IS NOT NULL

UNION ALL

SELECT 'IQ Test',
       COUNT(*),
       ROUND(AVG(TIMESTAMPDIFF(HOUR, t_iq, t_descriptive)),2)
FROM (
    SELECT StudentID,
           MAX(CASE WHEN Stage = 'IQ Test' THEN ExamDateTime END) AS t_iq,
           MAX(CASE WHEN Stage = 'Descriptive Exam' THEN ExamDateTime END) AS t_descriptive
    FROM masters_raw
    GROUP BY StudentID
) AS s
WHERE t_iq IS NOT NULL

UNION ALL

SELECT 'Descriptive Exam',
       COUNT(*),
       ROUND(AVG(TIMESTAMPDIFF(HOUR, t_descriptive, t_interview)),2)
FROM (
    SELECT StudentID,
           MAX(CASE WHEN Stage = 'Descriptive Exam' THEN ExamDateTime END) AS t_descriptive,
           MAX(CASE WHEN Stage = 'Face-to-Face Interview' THEN ExamDateTime END) AS t_interview
    FROM masters_raw
    GROUP BY StudentID
) AS s
WHERE t_descriptive IS NOT NULL

UNION ALL

SELECT 'Face-to-Face Interview',
       COUNT(*),
       NULL
FROM (
    SELECT StudentID,
           MAX(CASE WHEN Stage = 'Face-to-Face Interview' THEN ExamDateTime END) AS t_interview
    FROM masters_raw
    GROUP BY StudentID
) AS s
WHERE t_interview IS NOT NULL;
