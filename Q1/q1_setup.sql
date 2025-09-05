-- q1_setup.sql
-- Create DB, table, and load merged_masters.csv

CREATE DATABASE IF NOT EXISTS admissions;
USE admissions;

DROP TABLE IF EXISTS masters_raw;

CREATE TABLE masters_raw (
  StudentID VARCHAR(30) NOT NULL,
  FirstName VARCHAR(100),
  LastName VARCHAR(100),
  Age INT,
  Gender VARCHAR(20),
  City VARCHAR(100),
  State VARCHAR(100),
  Email VARCHAR(200),
  PhoneNumber VARCHAR(50),
  Stage VARCHAR(100),
  ExamDateTime DATETIME,
  Status VARCHAR(20)
);

LOAD DATA LOCAL INFILE '/Users/souradeepdas/Desktop/SSD Assignments/Assignment 1/merged_masters.csv'
INTO TABLE masters_raw
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' 
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
  StudentID,
  FirstName,
  LastName,
  Age,
  Gender,
  City,
  State,
  Email,
  PhoneNumber,
  Stage,
  @exam_dt,
  Status
)
SET ExamDateTime = STR_TO_DATE(@exam_dt, '%Y-%m-%d %H:%i:%s');

-- Indexes for faster queries
CREATE INDEX idx_student ON masters_raw(StudentID);
CREATE INDEX idx_stage ON masters_raw(Stage);
CREATE INDEX idx_city ON masters_raw(City);
CREATE INDEX idx_gender ON masters_raw(Gender);