==========================================================
CS6.302 - Software Systems Development
Assignment 1 - SQL and NoSQL
==========================================================

Author: Souradeep Das
Roll Number: 2025201004

----------------------------------------------------------
Contents of Submission
----------------------------------------------------------
This submission contains two folders, Q1 and Q2.
- Q1: SQL-based tasks using dataset1 (masters_exam_time_travel_Jan-Jun2025_part[1-3].csv, merged into merged_masters.csv)
- Q2: NoSQL-based tasks using dataset2 (temperatures + weather JSONL files, Jan–Jun 2025)

Each folder contains:
- SQL/NoSQL scripts
- Supporting files (datasets used)

----------------------------------------------------------
Execution Environment
----------------------------------------------------------
- MySQL version: 9.4.0 (Homebrew installation on macOS)
- MySQL Workbench 8.x (for development)
- Terminal client used: mysql CLI with --local-infile=1 enabled
- Operating System: macOS (Apple Silicon)
- Dataset1: merged_masters.csv (10,000 students, 4 stages)
- Dataset2: temperatures_India_100cities_2025_[Jan–Jun].jsonl and weather_India_100cities_2025_[Jan–Jun].jsonl

Configuration notes:
- MySQL: Enabled local_infile on both server and client side
- MongoDB: Installed via Homebrew (mongodb-community 6.x), using `mongosh` shell
- Path to datasets must be updated in import commands according to local machine

----------------------------------------------------------
Assumptions (Q1)
----------------------------------------------------------
1. Dataset schema:
   - Columns: StudentID, FirstName, LastName, Age, Gender, City, State, Email, PhoneNumber, Stage, ExamDateTime, Status
   - Status belongs to {'Pass','Fail'}
   - ExamDateTime consistent per stage for all students

2. Age bands for Q1b:
   - 18–20 years
   - 21–23 years
   - 24–25 years
   - All others grouped as 'unknown'

3. Admission Funnel (Q1a):
   - Stages: Technical Entrance Test -> IQ Test -> Descriptive Exam -> Face-to-Face Interview
   - Students may drop at any stage
   - Turnaround times computed in HOURS (rounded to 2 decimals)

4. Stored Procedure (Q1c):
   - Input: StudentID
   - Output 1: Student’s performance
   - Output 2: Peer performance grouped by Gender, City, Age Band
   - Peer comparison excludes the input student
   - Both Pass % and Fail % reported

----------------------------------------------------------
Instructions to Run (Q1)
----------------------------------------------------------

Step 1: Setup database and load dataset
---------------------------------------
    mysql --local-infile=1 -u root -p < q1_setup.sql

Step 2: Run Admission Funnel (Q1a)
----------------------------------
    mysql -u root -p admissions < q1a_funnel.sql

Step 3: Run Pass/Fail Rates (Q1b)
---------------------------------
    mysql -u root -p admissions < q1b_passrates.sql

Step 4: Create Stored Procedure (Q1c)
-------------------------------------
    mysql -u root -p admissions < q1c_procedure.sql
    CALL summarize_student('S202500001');

----------------------------------------------------------
Files in Q1
----------------------------------------------------------
- q1_setup.sql       -> Creates DB/table, loads dataset
- q1a_funnel.sql     -> Admission Funnel query (Q1a)
- q1b_passrates.sql  -> Pass Rates query (Q1b)
- q1c_procedure.sql   -> Stored Procedure (Q1c)

----------------------------------------------------------
Q2 - NoSQL - Dataset2 (temperatures + weather)
----------------------------------------------------------

Files
------------------------------------------------------
- temperatures_India_100cities_2025_Jan.jsonl
- temperatures_India_100cities_2025_Feb.jsonl
- temperatures_India_100cities_2025_Mar.jsonl
- temperatures_India_100cities_2025_Apr.jsonl
- temperatures_India_100cities_2025_May.jsonl
- temperatures_India_100cities_2025_Jun.jsonl
- weather_India_100cities_2025_Jan.jsonl
- weather_India_100cities_2025_Feb.jsonl
- weather_India_100cities_2025_Mar.jsonl
- weather_India_100cities_2025_Apr.jsonl
- weather_India_100cities_2025_May.jsonl
- weather_India_100cities_2025_Jun.jsonl

Scripts included (in Q2 folder)
------------------------------
- q2a.js   -> Q2a: daily avg per city by month, monthly avg per city, hottest & coldest cities (Jan–Jun)
- q2b.js   -> Q2b: top 5 hottest/coldest days nationwide, rain-check for a city/date, 7-day moving average for a city

How to import the JSONL files (exact commands)
----------------------------------------------
Note: files are JSONL (one JSON object per line). Do NOT use --jsonArray.

# Temperatures
mongoimport --db weatherdb --collection temperatures --file temperatures_India_100cities_2025_Jan.jsonl
... repeat for Feb–Jun ...

# Weather
mongoimport --db weatherdb --collection weather --file weather_India_100cities_2025_Jan.jsonl
... repeat for Feb–Jun ...


Indexes (recommended for performance)
-------------------------------------
db.temperatures.createIndex({ city: 1, date: 1 })
db.weather.createIndex({ city: 1, date: 1 })

----------------------------------------------------------
Assumptions (Q2)
----------------------------------------------------------
- Dataset schema matches readme2.txt.
- One record per city per day exists in both collections.
- Date strings are ISO "YYYY-MM-DD", parsed with $dateFromString.
- Units: temperature in Celsius, precipitation in mm.
- Missing temp.avg_c ignored in averages. Missing precip_mm = 0, missing condition = "".
- Duplicate city/day records handled by grouping and averaging.
- Hottest/coldest cities: based on average across Jan 1–Jun 30.
- Top 5 hottest/coldest days: based on national daily average (all cities).
- Rain-check: raining=true if precip_mm > 0 OR condition contains {rain, drizzle, shower, thunder}.
- 7-day moving average: computed with $setWindowFields, documents: [-6,0]. Requires MongoDB 5.0+.
- For demonstration in q2b.js, the city parameter is set to "Kolkata" by default (both for rain-check and 7-day moving average).
- These scripts can be reused for any city by editing the variables CHECK_CITY and MOVING_CITY in q2b.js.
- Outputs rounded to 2 decimals.
- No outlier filtering applied.
- City names not canonicalized (Bengaluru != Bangalore).

----------------------------------------------------------
Instructions to Run (Q2)
----------------------------------------------------------

Step 1: Import datasets as shown above.

Step 2: Run Q2a
---------------
    mongosh weatherdb q2/q2a.js

Step 3: Run Q2b
---------------
    mongosh weatherdb q2/q2b.js


All code has been reviewed, tested, and validated by the author
(Souradeep Das).

----------------------------------------------------------
End of README
----------------------------------------------------------