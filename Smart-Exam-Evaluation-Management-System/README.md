# Smart Exam & Evaluation Management System

A full-stack DBMS project for a secure online examination platform with anti-cheating mechanisms, secure exam data storage, automated evaluation, ranking, role-based login, activity tracking and audit logs.

## Tech Stack

- Frontend: HTML, CSS, JavaScript
- Backend: Node.js, Express.js
- Database: MySQL
- Deployment: Vercel-compatible API structure
- Database hosting: Railway, PlanetScale, Aiven MySQL, Clever Cloud MySQL or any MySQL 8 compatible host

## Project Structure

```text
Smart-Exam-Evaluation-Management-System/
  api/
    index.js
  client/
    index.html
    styles.css
    script.js
  server/
    app.js
    index.js
    config/
      db.js
    controllers/
    middleware/
    models/
    routes/
  sql/
    01_create_database.sql
    02_create_tables.sql
    03_insert_sample_data.sql
    04_views.sql
    05_procedures.sql
    06_functions.sql
    07_triggers.sql
    08_complex_queries.sql
    09_transactions.sql
  .env.example
  package.json
  vercel.json
```

## Synopsis Coverage

The project implements:

- Admin, faculty and student login
- Student registration
- Admin management views for students and faculty
- Admin activity log monitoring and reports
- Faculty exam creation
- Faculty question insertion API
- Faculty attempt monitoring
- Ranking generation through stored procedure
- Student exam listing
- Exam attempt interface
- Auto-save of responses
- Instant result generation
- Student result dashboard
- Tab switch detection
- Failed login tracking
- Exam start and submission logging
- Suspicious activity logging
- Audit logs with severity

## Exact Tables

The database uses the exact required entity names:

- `student`
- `faculty`
- `admin`
- `exam`
- `question`
- `attempt`
- `response`
- `result`
- `activity_log`

The schema includes primary keys, foreign keys, `NOT NULL`, `UNIQUE`, `CHECK`, indexes and `ON DELETE` / `ON UPDATE` rules. Tables are normalized to 3NF: student, faculty, admin, exam, question, attempt, response, result and activity logs store facts about one entity and avoid repeating groups or transitive dependencies.

## Sample Indian Data

Seed data uses Indian and Punjab-focused academic data:

- Students: Harpreet Singh, Gurleen Kaur, Jaspreet Kaur, Manpreet Singh, Navjot Kaur, Sukhdeep Singh
- Faculty: Dr. Simranjit Kaur, Prof. Rajveer Singh, Dr. Amandeep Singh, Prof. Kirandeep Kaur
- Admin: Amanpreet Kaur
- Departments: CSE, COE, ENC, ECE
- Cities: Patiala, Ludhiana, Amritsar, Jalandhar, Chandigarh, Mohali

Seeded password for every sample account:

```text
Password@123
```

Useful login examples:

```text
Student: harpreet.singh@thapar.edu
Faculty: simranjit.kaur@thapar.edu
Admin: amanpreet.kaur@thapar.edu
Password: Password@123
```

## Local Setup

1. Install Node.js 18 or newer.
2. Install MySQL 8 or use an online MySQL database.
3. Create a local `.env` file from `.env.example`.

```bash
cp .env.example .env
npm install
```

4. Run SQL files in order:

```bash
mysql -u root -p < sql/01_create_database.sql
mysql -u root -p smart_exam_db < sql/02_create_tables.sql
mysql -u root -p smart_exam_db < sql/03_insert_sample_data.sql
mysql -u root -p smart_exam_db < sql/04_views.sql
mysql -u root -p smart_exam_db < sql/05_procedures.sql
mysql -u root -p smart_exam_db < sql/06_functions.sql
mysql -u root -p smart_exam_db < sql/07_triggers.sql
```

5. Start the project:

```bash
npm run dev
```

Open:

```text
http://localhost:5000
```

Health check:

```text
http://localhost:5000/api/health
```

## Online MySQL Connection

### Railway

1. Create a Railway project.
2. Add a MySQL database.
3. Copy host, port, username, password and database name.
4. Put them in Vercel environment variables:

```text
DB_HOST=...
DB_PORT=3306
DB_USER=...
DB_PASSWORD=...
DB_NAME=railway
JWT_SECRET=use-a-long-secret-value
NODE_ENV=production
```

5. Use Railway's MySQL query console or local MySQL client to run files from `sql/` in order.

### PlanetScale

1. Create a PlanetScale database.
2. Create a password for the production branch.
3. Add the host, username, password and database name to Vercel environment variables.
4. Run schema files using the PlanetScale console or CLI.
5. If strict foreign key mode is disabled for a branch, enable foreign key support or choose a MySQL host that supports InnoDB foreign keys for DBMS viva demonstration.

## Vercel Deployment

This project is Vercel-ready:

- `api/index.js` exposes the Express app as a serverless function.
- `vercel.json` routes `/api/*` to the backend.
- Static frontend files are served from `client/`.

Deployment steps:

1. Push this folder to a GitHub repository.
2. Import the repository in Vercel.
3. Add environment variables from `.env.example`.
4. Connect the Vercel project to an online MySQL host.
5. Run the SQL files on the online MySQL database.
6. Deploy.

## Viva Notes

Important DBMS concepts demonstrated:

- 3NF normalized schema
- Entity relationships through foreign keys
- Role-based access mapped to separate `student`, `faculty` and `admin` tables
- Automated evaluation through `calculate_result()`
- Ranking through `generate_rankings()`
- Reusable scalar functions:
  - `get_student_score()`
  - `calculate_average_marks()`
  - `check_exam_status()`
- Anti-cheating triggers:
  - duplicate attempt prevention
  - exam start audit log
  - response auto-evaluation
  - suspicious activity log
  - result generation after submission
- Complex query file includes joins, nested subqueries, correlated subqueries, aggregate functions, `GROUP BY`, `HAVING`, ranking queries, top scorers and faculty performance reports.
- Transaction file demonstrates `COMMIT`, `ROLLBACK`, `SAVEPOINT` and ACID explanation.

## API Summary

```text
POST /api/auth/login
POST /api/auth/register
GET  /api/auth/me

GET  /api/student/exams
GET  /api/student/results

POST /api/faculty/exams
POST /api/faculty/exams/:examId/questions
GET  /api/faculty/attempts
GET  /api/faculty/exams/:examId/rankings

GET  /api/admin/summary
GET  /api/admin/students
GET  /api/admin/faculty
GET  /api/admin/logs
GET  /api/admin/reports

GET  /api/exams
GET  /api/exams/:examId
POST /api/exams/:examId/start
POST /api/exams/attempts/:attemptId/responses
POST /api/exams/attempts/:attemptId/submit
POST /api/exams/attempts/:attemptId/suspicious
```

## Important MySQL Note

Run files in order from `01` to `09`. Procedures and triggers use `DELIMITER $$`, MySQL `ENUM`, `CHECK`, `AUTO_INCREMENT`, `DENSE_RANK()` and InnoDB foreign keys. No PostgreSQL-specific syntax is used.
