[README.md](https://github.com/user-attachments/files/27563469/README.md)
# Smart Exam & Evaluation Management System (Anti-Cheating Oriented)

A complete full-stack web project submitted for B.Tech 2nd Year Computer Engineering, course UCS310 - Database Management Systems at Thapar Institute of Engineering and Technology.

## Features

- **Role-Based Access**: Secure login and dashboards for Admin, Faculty, and Students.
- **Exam Management**: Faculty can create exams and add multiple-choice questions.
- **Anti-Cheating System**: Real-time browser-level monitoring (fullscreen enforcement, tab-switch detection, keyboard shortcut blocking) that auto-submits exams on violation.
- **Auto-Evaluation**: PL/SQL triggers automatically grade exams upon submission, calculate total scores, and update student rankings globally.
- **Activity Logging**: Comprehensive database logs for every exam started, submitted, or cheating attempt.

## Technology Stack

- **Frontend**: HTML5, CSS3 (Vanilla), JavaScript (Vanilla)
- **Backend**: Python 3, Flask
- **Database**: Oracle XE (18c/21c)
- **Authentication**: PyJWT (JSON Web Tokens) & bcrypt

## Project Structure

```
/project-root
  /backend
    app.py                    # Flask application entry point
    db.py                     # Oracle oracledb connection pool setup
    config.py                 # Environment variables loader
    requirements.txt          # Python dependencies
    .env                      # Sensitive configuration
    /middleware               # JWT and Role-Based verification decorators
    /routes                   # API endpoint blueprints

  /database
    schema.sql                # Table definitions and constraints
    plsql.sql                 # Triggers, Procedures, Functions, Views
    seed.sql                  # Initial mock data
  /frontend
    /css                      # Styling files
    /js                       # Frontend logic (auth, dashboard, exam, anti-cheat)
    /pages                    # HTML Views
  normalization.md            # Proof of 1NF, 2NF, and 3NF normalization
```

## Setup Instructions

### 1. Database Setup (Oracle XE)

1. Open **Oracle SQL Developer**.
2. Connect to your local Oracle Database (e.g., `localhost:1521/XEPDB1` or `XE`).
3. Create a dedicated user (optional but recommended) or use an existing one (like `SYSTEM`).
4. Execute the SQL scripts in the following order:
   - Run `database/schema.sql` to create tables and sequences.
   - Run `database/plsql.sql` to create triggers, procedures, functions, and views.
   - Run `database/seed.sql` to insert initial test data.

### 2. Backend Setup (Python / Flask)

1. Ensure you have **Python 3** installed.
2. Open a terminal in the `/backend` directory of this project.
3. (Optional but recommended) Create and activate a virtual environment:
   - Windows: `python -m venv venv` and `.\venv\Scripts\activate`
   - Mac/Linux: `python3 -m venv venv` and `source venv/bin/activate`
4. Install the required dependencies (ensure pip and setuptools are updated first to avoid build errors):
   ```bash
   python -m pip install --upgrade pip setuptools wheel
   pip install -r requirements.txt
   ```
5. Configuration: Ensure your `.env` settings match your Oracle SQL Developer credentials (`DB_USER`, `DB_PASSWORD`, `DB_DSN`). 
   - Note: The project uses `oracledb`. If you need thick mode, ensure the Oracle Instant Client path is correct, or Oracle is locally installed.
6. Start the server:
   ```bash
   python app.py
   ```
   (The server will run on `http://localhost:3000` to perfectly match the frontend expectations)

### 3. Accessing the Application

Open your browser and navigate to:
`http://localhost:3000/` (This redirects to `login.html`).

### Test Credentials (from Seed Data)

All passwords are: `password123`

| Role | Email |
| :--- | :--- |
| **Admin** | admin@tipt.edu |
| **Faculty 1** | alice@tipt.edu |
| **Faculty 2** | bob@tipt.edu |
| **Faculty 3** | simran@tipt.edu |
| **Student 1** | john@student.tipt.edu |
| **Student 2 (Vanshika)** | van@student.tipt.edu |
| **Student 3 (Nandini)** | nan@student.tipt.edu |
| **Student 4** | rahul@student.tipt.edu |

## Demonstrating Features

1. **Anti-Cheat**: Login as a student, start an exam. Try opening a new tab, pressing F12, or exiting fullscreen. You will see a warning banner. At 3 warnings, the exam auto-submits.
2. **Auto-Grading & Ranking**: Once submitted, go to "My Results". The PL/SQL triggers will have automatically calculated the score based on the `QUESTION` table's `correct_option`, and updated the `RESULT` rank.
3. **Faculty Logs**: Login as Faculty, go to "View Logs" to see the cheating violations recorded for the students who took the exam.
