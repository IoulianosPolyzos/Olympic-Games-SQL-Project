# 🏅 Olympic Games SQL Project

This project implements a complete relational database for managing Olympic Games data, including countries, athletes, events, participations, and medals.

## 📁 Files

- **`create.sql`**: Creates all database tables with primary/foreign key constraints and checks.
- **`insert.sql`**: Populates the database with sample data (countries, athletes, events, participations).
- **`select.sql`**: Contains complex SQL queries to extract insights and statistics.
- **`drop.sql`**: Drops all tables to reset the database.

## 📊 SQL Queries (`select.sql`)

1. **Athletes in 2024 who previously won medals in the same event**
2. **Number of athletes per event in the 2024 Olympics**
3. **Events that have appeared in fewer than 2 Olympic Games**
4. **Country with the most gold medals**
5. **Total Olympic participations of a specific athlete**

## 🛠 Technologies

- Oracle SQL / PL-SQL (compatible with `VARCHAR2`, `NUMBER`)
- Relational integrity with foreign keys and constraints

## 🧪 How to Run

1. Run `create.sql` to create the schema
2. Run `insert.sql` to populate the tables
3. Run `select.sql` to execute the analytical queries
4. Run `drop.sql` to clean up the schema
