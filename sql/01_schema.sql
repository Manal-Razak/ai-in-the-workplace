-- Database: ai_workplace (PostgreSQL)
-- Creates the 3 tables loaded from the cleaned CSVs (exported from the Kaggle notebook).

-- Table 1: Eurostat AI adoption by country, year, company size and indicator
CREATE TABLE eu_adoption (
    id            SERIAL PRIMARY KEY,
    geo           TEXT,
    year          INT,
    size_emp      TEXT,
    indicator     TEXT,
    value_pct     NUMERIC,
    is_unreliable BOOLEAN
);

-- Table 2: AI usage and augmentation/automation by SOC major job group (Anthropic Economic Index)
CREATE TABLE job_groups (
    major_code    TEXT PRIMARY KEY,
    major_title   TEXT,
    usage_pct     NUMERIC,
    augmentation  NUMERIC,
    automation    NUMERIC
);

-- Table 3: AI usage and augmentation/automation by O*NET task
CREATE TABLE tasks (
    task_name     TEXT,
    major_code    TEXT,
    major_title   TEXT,
    usage_pct     NUMERIC,
    augmentation  NUMERIC,
    automation    NUMERIC,
    start_here    BOOLEAN
);


UPDATE eu_adoption SET indicator = CASE
  WHEN indicator LIKE '%ever considered%' THEN 'considered'
  WHEN indicator LIKE '%at least one of the AI technologies%' THEN 'using_ai'
  WHEN indicator LIKE '%purposes%' THEN 'using_purpose'
  WHEN indicator LIKE '%own employees%' THEN 'own_employees'
  ELSE indicator END;


SELECT DISTINCT indicator FROM eu_adoption;

-- Recompute start_here with the ADJUSTED augmentation share (augmentation among classified
-- conversations only). Raw augmentation is biased low for rare tasks, which have more unclassified conversations.
UPDATE tasks SET start_here = COALESCE(
      usage_pct > (SELECT PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY usage_pct) FROM tasks)
  AND augmentation / NULLIF(augmentation + automation, 0) >
      (SELECT PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY augmentation / NULLIF(augmentation + automation, 0)) FROM tasks)
  AND augmentation > automation
, FALSE);


SELECT COUNT(*) FROM tasks WHERE start_here;
