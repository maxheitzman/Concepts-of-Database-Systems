# SQL Homework Part 1: SoccerHub Database

**Course:** CS 4354 - Concepts of Database Systems  
**Author:** Max Heitzman (John Heitzman)  
**Assignment:** Homework 2 Part 1  
**Date:** October 26, 2025

## 📋 Overview

This assignment implements a complete relational database system for a soccer/football management system called "SoccerHub". The database tracks teams, players, matches, and player appearances with proper normalization and foreign key relationships.

## 🎯 Learning Objectives

- Design and implement a normalized relational database schema
- Create tables with appropriate data types and constraints
- Establish foreign key relationships between tables
- Write complex SQL queries including JOINs, aggregations, and subqueries
- Identify and fix common SQL query errors

## 📁 Database Schema

### Tables

1. **Team**
   - `teamId` (PK, AUTO_INCREMENT)
   - `name` (UNIQUE, NOT NULL)
   - `city` (NOT NULL)
   - `stadium` (nullable)

2. **Player**
   - `playerId` (PK, AUTO_INCREMENT)
   - `fullName` (NOT NULL)
   - `teamId` (FK → Team.teamId, nullable for free agents)
   - `position` (nullable)
   - `birthYear` (nullable)

3. **Match**
   - `matchId` (PK, AUTO_INCREMENT)
   - `homeTeamId` (FK → Team.teamId, NOT NULL)
   - `awayTeamId` (FK → Team.teamId, NOT NULL)
   - `matchDate` (NOT NULL)
   - `stadium` (nullable)
   - `homeGoals` (nullable)
   - `awayGoals` (nullable)

4. **Appearance**
   - Composite PK: (`matchId`, `playerId`)
   - `teamId` (FK → Team.teamId, NOT NULL)
   - `minutes` (nullable)
   - `goals` (nullable)
   - `assists` (nullable)

## 🔧 Key Features

### Database Design
- **Normalization**: Proper 3NF design with no redundant data
- **Foreign Keys**: All relationships properly enforced
- **Data Integrity**: NOT NULL constraints where appropriate
- **Flexibility**: NULL values allowed for optional fields

### Sample Data
- 6 teams (Real Madrid, FC Barcelona, Liverpool, Manchester City, PSG, AC Milan)
- 14 players across various positions
- 8 matches with scores and dates
- Multiple player appearances with statistics

## 📊 SQL Queries Implemented

### Query 1: List all teams ordered by city, name
```sql
SELECT teamId, name, city, stadium 
FROM Team 
ORDER BY city, name;
```

### Query 2: Teams whose stadium contains 'Park'
```sql
SELECT * FROM Team 
WHERE stadium LIKE '%Park%';
```

### Query 3: Players with no team (free agents)
```sql
SELECT * FROM Player 
WHERE teamId IS NULL 
ORDER BY fullName;
```

### Query 4: Draw matches
```sql
SELECT * FROM `Match` 
WHERE homeGoals = awayGoals 
   OR (homeGoals IS NULL AND awayGoals IS NULL);
```

### Query 5: Player goals summary
```sql
SELECT p.playerId, p.fullName, SUM(a.goals) AS totalGoals 
FROM Player p 
INNER JOIN Appearance a ON p.playerId = a.playerId 
GROUP BY p.playerId, p.fullName 
ORDER BY totalGoals DESC, p.fullName;
```

### Query 6: Players with 2+ appearances
```sql
SELECT p.playerId, p.fullName, COUNT(*) AS appearancesCount 
FROM Player p 
INNER JOIN Appearance a ON p.playerId = a.playerId 
GROUP BY p.playerId, p.fullName 
HAVING COUNT(*) >= 2 
ORDER BY appearancesCount DESC, p.fullName;
```

### Query 7: Match details on/after 2025-09-10
```sql
SELECT m.matchDate, p.fullName, t.name AS teamName, a.minutes, a.goals 
FROM `Match` m 
INNER JOIN Appearance a ON m.matchId = a.matchId 
INNER JOIN Player p ON a.playerId = p.playerId 
INNER JOIN Team t ON a.teamId = t.teamId 
WHERE m.matchDate >= '2025-09-10' 
ORDER BY m.matchDate, p.fullName;
```

### Query 8: Players who never played
```sql
SELECT p.playerId, p.fullName, p.teamId 
FROM Player p 
LEFT JOIN Appearance a ON p.playerId = a.playerId 
WHERE a.playerId IS NULL 
ORDER BY p.playerId;
```

## 🐛 Broken Queries Analysis

The assignment also includes analysis and fixes for 10 common SQL errors:

1. **Missing GROUP BY** - Aggregate functions require GROUP BY
2. **NULL handling with NOT IN** - NOT IN with NULLs returns unexpected results
3. **Wrong ORDER BY position** - ORDER BY must come after FROM/JOIN
4. **Underscore wildcard** - Underscore matches any character in LIKE
5. **Wrong join condition** - Joining unrelated columns
6. **Alias in WHERE clause** - Cannot use aggregate aliases in WHERE, use HAVING
7. **HAVING without GROUP BY** - HAVING requires GROUP BY
8. **NULL comparison with =** - Must use IS NULL instead of = NULL
9. **Missing subquery alias** - Subqueries in FROM need aliases
10. **Wrong JOIN type** - RIGHT JOIN may exclude desired rows

Each broken query is documented with:
- The original (broken) query
- The issue identified
- The corrected query

## 🚀 Usage

### Setting Up the Database

```bash
# Connect to MySQL
mysql -u root -p

# Run the SQL script
source soccerhub_homework.sql
# OR
mysql -u root -p < soccerhub_homework.sql
```

### Running Queries

All queries are included in the SQL file. You can:
1. Run the entire file to set up the database and see all results
2. Copy individual queries to test them separately
3. Modify queries to explore the data

## 📚 Key SQL Concepts Demonstrated

- **Data Definition Language (DDL)**: CREATE TABLE, CREATE DATABASE
- **Data Manipulation Language (DML)**: INSERT, SELECT
- **JOINs**: INNER JOIN, LEFT JOIN
- **Aggregations**: COUNT, SUM, GROUP BY, HAVING
- **Filtering**: WHERE, LIKE, IS NULL, date comparisons
- **Sorting**: ORDER BY with multiple columns
- **Constraints**: PRIMARY KEY, FOREIGN KEY, UNIQUE, NOT NULL
- **Data Types**: INT, VARCHAR, DATE, TINYINT, SMALLINT

## 🎓 Learning Outcomes

- ✅ Designed normalized database schema
- ✅ Implemented proper foreign key relationships
- ✅ Wrote complex queries with multiple JOINs
- ✅ Used aggregations and GROUP BY effectively
- ✅ Identified and fixed common SQL errors
- ✅ Handled NULL values appropriately
- ✅ Used appropriate data types and constraints

## 📖 References

- MySQL Documentation: https://dev.mysql.com/doc/
- SQL Tutorial: https://www.w3schools.com/sql/
- Database Design Principles: Normalization, Referential Integrity

---

*This assignment demonstrates comprehensive understanding of relational database design and SQL query writing, including complex joins, aggregations, and error identification.*

