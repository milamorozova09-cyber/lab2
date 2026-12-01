-- =========================================================
-- PRAKTICHESKAYA RABOTA №2
-- PostgreSQL, variant 15
-- Database: college_schedule
-- Schema: public
--
-- Existing tables:
--   public.groups(group_number, max_people, faculty_code, curator)
--   public.schedule(group_number, lab_number, discipline, weekday, lesson_number)
--
-- IMPORTANT:
-- In the known schema there is no separate "course" column.
-- The examples below assume group numbers encode the course as:
--   1st course: 100-199
--   2nd course: 200-299
-- CHECK your actual group numbers first and change these ranges
-- if your numbering convention is different.
-- =========================================================


-- 0. CHECK TABLES AND DATA
-- Run this block first to confirm the tables and see group numbers.

SELECT *
FROM public.groups
ORDER BY group_number;

SELECT *
FROM public.schedule
ORDER BY weekday, lesson_number, lab_number;

-- List distinct group numbers to identify how course is encoded.
SELECT DISTINCT group_number
FROM public.groups
ORDER BY group_number;

-- List exact weekday spellings stored in the database.
SELECT DISTINCT weekday
FROM public.schedule
ORDER BY weekday;


-- =========================================================
-- 1. SELECT: laboratories occupied on Monday, lesson 2
-- =========================================================

SELECT DISTINCT lab_number
FROM public.schedule
WHERE weekday = 'Понедельник'
  AND lesson_number = 2
ORDER BY lab_number;


-- =========================================================
-- 2. SELECT: second-course groups in lab 106 on Wednesdays
-- Assumption: second-course group numbers are 200-299.
-- Change the range if the check in section 0 shows another
-- numbering convention.
-- =========================================================

SELECT DISTINCT g.group_number
FROM public.groups AS g
INNER JOIN public.schedule AS s
    ON s.group_number = g.group_number
WHERE g.group_number BETWEEN 200 AND 299
  AND s.lab_number = 106
  AND s.weekday = 'Среда'
ORDER BY g.group_number;


-- =========================================================
-- 3. CREATE TABLE: data from query 1, all schedule columns
-- plus group information for the groups occupying the labs.
-- Run only once. If the table already exists, inspect it
-- before deciding whether to rename or remove it.
-- =========================================================

CREATE TABLE public.variant15_table AS
SELECT
    s.group_number,
    s.lab_number,
    s.discipline,
    s.weekday,
    s.lesson_number,
    g.max_people,
    g.faculty_code,
    g.curator
FROM public.schedule AS s
INNER JOIN public.groups AS g
    ON g.group_number = s.group_number
WHERE s.weekday = 'Понедельник'
  AND s.lesson_number = 2;


-- Check the created table.
SELECT *
FROM public.variant15_table
ORDER BY lab_number, group_number;


-- =========================================================
-- 4. INSERT INTO ... SELECT:
-- add the schedules of all first-course groups.
-- Assumption: first-course group numbers are 100-199.
-- Keep the SELECT column order identical to the table.
-- =========================================================

INSERT INTO public.variant15_table
    (group_number, lab_number, discipline, weekday, lesson_number,
     max_people, faculty_code, curator)
SELECT
    s.group_number,
    s.lab_number,
    s.discipline,
    s.weekday,
    s.lesson_number,
    g.max_people,
    g.faculty_code,
    g.curator
FROM public.schedule AS s
INNER JOIN public.groups AS g
    ON g.group_number = s.group_number
WHERE g.group_number BETWEEN 100 AND 199;


-- Check the added rows.
SELECT *
FROM public.variant15_table
ORDER BY group_number, weekday, lesson_number;


-- =========================================================
-- 5. UPDATE:
-- move lessons one position up on Tuesday, Thursday, Saturday.
-- "One position up" is interpreted as lesson_number - 1.
-- A lesson already on position 1 cannot be moved further up,
-- so it is left unchanged to avoid lesson number 0.
-- =========================================================

UPDATE public.variant15_table
SET lesson_number = lesson_number - 1
WHERE weekday IN ('Вторник', 'Четверг', 'Суббота')
  AND lesson_number > 1;


-- Check the updated rows.
SELECT *
FROM public.variant15_table
WHERE weekday IN ('Вторник', 'Четверг', 'Суббота')
ORDER BY weekday, lesson_number, lab_number;


-- =========================================================
-- 6. DELETE:
-- delete all lessons in laboratory 106 on Mondays.
-- =========================================================

DELETE FROM public.variant15_table
WHERE lab_number = 106
  AND weekday = 'Понедельник';


-- Check that no matching rows remain.
SELECT *
FROM public.variant15_table
WHERE lab_number = 106
  AND weekday = 'Понедельник';


-- =========================================================
-- 7. GROUP BY + COUNT:
-- count lessons by weekday for each laboratory.
-- =========================================================

SELECT
    lab_number,
    weekday,
    COUNT(*) AS lesson_count
FROM public.variant15_table
GROUP BY lab_number, weekday
ORDER BY lab_number, weekday;


-- =========================================================
-- END OF PRACTICAL WORK №2, VARIANT 15
-- =========================================================
