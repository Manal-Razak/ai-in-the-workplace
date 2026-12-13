DROP TABLE IF EXISTS tasks, job_groups, eu_adoption;

CREATE TABLE job_groups (
    major_code    VARCHAR(7) PRIMARY KEY,
    major_title   TEXT NOT NULL,
    usage_pct     NUMERIC,
    augmentation  NUMERIC,
    automation    NUMERIC
);

CREATE TABLE tasks (
    task_id       SERIAL PRIMARY KEY,
    task_name     TEXT NOT NULL,
    major_code    VARCHAR(7) REFERENCES job_groups(major_code),
    major_title   TEXT,
    usage_pct     NUMERIC,
    augmentation  NUMERIC,
    automation    NUMERIC,
    start_here    BOOLEAN
);

CREATE TABLE eu_adoption (
    id            SERIAL PRIMARY KEY,
    geo           TEXT,
    year          INT,
    size_emp      TEXT,
    indicator     TEXT,
    value_pct     NUMERIC,
    is_unreliable BOOLEAN
);



SELECT 'eu' AS t, COUNT(*) FROM eu_adoption
UNION ALL SELECT 'jobs', COUNT(*) FROM job_groups
UNION ALL SELECT 'tasks', COUNT(*) FROM tasks;