-- 01_create_database.sql
-- Creates the MySQL database for the Smart Exam & Evaluation Management System.
-- This file is intentionally separate so the viva examiner can see the database boundary.

CREATE DATABASE IF NOT EXISTS smart_exam_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;

USE smart_exam_db;

-- The project uses MySQL only. No PostgreSQL SERIAL or RETURNING syntax is used.
