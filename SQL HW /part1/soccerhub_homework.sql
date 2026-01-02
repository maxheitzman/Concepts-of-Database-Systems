-- CS 4354 Homework 2 Part 1
-- John Heitzman R11626572
-- October 26, 2025

CREATE DATABASE IF NOT EXISTS soccerhub;
USE soccerhub;

-- Create Team table
CREATE TABLE Team (
    teamId INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(80) NOT NULL UNIQUE,
    city VARCHAR(80) NOT NULL,
    stadium VARCHAR(80) NULL
);

-- Create Player table
CREATE TABLE Player (
    playerId INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    fullName VARCHAR(100) NOT NULL,
    teamId INT UNSIGNED NULL,
    position VARCHAR(20) NULL,
    birthYear SMALLINT NULL,
    FOREIGN KEY (teamId) REFERENCES Team(teamId)
);

-- Create Match table
CREATE TABLE `Match` (
    matchId INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    homeTeamId INT UNSIGNED NOT NULL,
    awayTeamId INT UNSIGNED NOT NULL,
    matchDate DATE NOT NULL,
    stadium VARCHAR(80) NULL,
    homeGoals TINYINT NULL,
    awayGoals TINYINT NULL,
    FOREIGN KEY (homeTeamId) REFERENCES Team(teamId),
    FOREIGN KEY (awayTeamId) REFERENCES Team(teamId)
);

-- Create Appearance table
CREATE TABLE Appearance (
    matchId INT UNSIGNED NOT NULL,
    playerId INT UNSIGNED NOT NULL,
    teamId INT UNSIGNED NOT NULL,
    minutes SMALLINT NULL,
    goals TINYINT NULL,
    assists TINYINT NULL,
    PRIMARY KEY (matchId, playerId),
    FOREIGN KEY (matchId) REFERENCES `Match`(matchId),
    FOREIGN KEY (playerId) REFERENCES Player(playerId),
    FOREIGN KEY (teamId) REFERENCES Team(teamId)
);

-- Insert teams
INSERT INTO Team VALUES
(1, 'Real Madrid', 'Madrid', 'Santiago Bernabéu'),
(2, 'FC Barcelona', 'Barcelona', 'Olympic Stadium'),
(3, 'Liverpool', 'Liverpool', 'Anfield'),
(4, 'Manchester City', 'Manchester', 'Etihad Stadium'),
(5, 'Paris Saint-Germain', 'Paris', 'Parc des Princes'),
(6, 'AC Milan', 'Milan', 'San Siro');

-- Insert players
INSERT INTO Player VALUES
(1, 'Vinícius Júnior', 1, 'FW', 2000),
(2, 'Jude Bellingham', 1, 'MF', 2003),
(3, 'Robert Lewandowski', 2, 'FW', 1988),
(4, 'Pedri', 2, 'MF', 2002),
(5, 'Mohamed Salah', 3, 'FW', 1992),
(6, 'Virgil van Dijk', 3, 'DF', 1991),
(7, 'Erling Haaland', 4, 'FW', 2000),
(8, 'Kevin De Bruyne', 4, 'MF', 1991),
(9, 'Kylian Mbappé', 5, 'FW', 1998),
(10, 'Marquinhos', 5, 'DF', 1994),
(11, 'Alisson Becker', 3, 'GK', 1992),
(12, 'Theo Hernández', 6, 'DF', 1997),
(13, 'Paulo Souza', NULL, 'FW', 1999),
(14, 'İlkay Gündoğan', 2, 'MF', 1990);

-- Insert matches
INSERT INTO `Match` VALUES
(1, 1, 2, '2025-09-01', 'Santiago Bernabéu', 2, 1),
(2, 3, 5, '2025-09-05', 'Anfield', 0, 0),
(3, 2, 4, '2025-09-10', 'Olympic Stadium', 2, 3),
(4, 1, 5, '2025-09-15', 'Santiago Bernabéu', 1, 2),
(5, 4, 3, '2025-09-20', 'Etihad Stadium', 1, 1),
(6, 5, 2, '2025-09-25', 'Parc des Princes', 2, 0),
(7, 1, 3, '2025-10-02', 'Santiago Bernabéu', 0, 1),
(8, 4, 5, '2025-10-10', 'Etihad Stadium', NULL, NULL);

-- Insert appearances
INSERT INTO Appearance VALUES
(1, 1, 1, 90, 1, 0), (1, 2, 1, 88, 1, 1), (1, 3, 2, 90, 1, 0), (1, 4, 2, 90, 0, 1),
(2, 5, 3, 90, 0, 0), (2, 6, 3, 90, 0, 0), (2, 9, 5, 90, 0, 0), (2, 10, 5, 65, 0, NULL),
(3, 3, 2, 90, 1, 0), (3, 4, 2, 85, 1, 1), (3, 7, 4, 90, 2, 0), (3, 8, 4, 88, 1, 1),
(4, 1, 1, 90, 0, 1), (4, 2, 1, 90, 1, 0), (4, 9, 5, 90, 1, 0), (4, 10, 5, 90, 1, 0),
(5, 7, 4, 90, 1, 0), (5, 8, 4, 80, 0, 1), (5, 5, 3, 90, 1, 0), (5, 6, 3, 90, 0, 0),
(6, 9, 5, 90, 1, 1), (6, 10, 5, 90, 1, 0), (6, 3, 2, 90, 0, 0), (6, 4, 2, 78, 0, NULL),
(7, 1, 1, 90, 0, 0), (7, 2, 1, 75, 0, NULL), (7, 5, 3, 90, 1, 0), (7, 6, 3, 90, 0, 0);

-- Query 1: List all teams ordered by city, name
SELECT teamId, name, city, stadium FROM Team ORDER BY city, name;

-- Query 2: Teams whose stadium contains 'Park'
SELECT * FROM Team WHERE stadium LIKE '%Park%';

-- Query 3: Players with no team (free agents)
SELECT * FROM Player WHERE teamId IS NULL ORDER BY fullName;

-- Query 4: Draw matches
SELECT * FROM `Match` WHERE homeGoals = awayGoals OR (homeGoals IS NULL AND awayGoals IS NULL);

-- Query 5: Player goals summary
SELECT p.playerId, p.fullName, SUM(a.goals) AS totalGoals FROM Player p INNER JOIN Appearance a ON p.playerId = a.playerId GROUP BY p.playerId, p.fullName ORDER BY totalGoals DESC, p.fullName;

-- Query 6: Players with 2+ appearances
SELECT p.playerId, p.fullName, COUNT(*) AS appearancesCount FROM Player p INNER JOIN Appearance a ON p.playerId = a.playerId GROUP BY p.playerId, p.fullName HAVING COUNT(*) >= 2 ORDER BY appearancesCount DESC, p.fullName;

-- Query 7: Match details on/after 2025-09-10
SELECT m.matchDate, p.fullName, t.name AS teamName, a.minutes, a.goals FROM `Match` m INNER JOIN Appearance a ON m.matchId = a.matchId INNER JOIN Player p ON a.playerId = p.playerId INNER JOIN Team t ON a.teamId = t.teamId WHERE m.matchDate >= '2025-09-10' ORDER BY m.matchDate, p.fullName;

-- Query 8: Players who never played
SELECT p.playerId, p.fullName, p.teamId FROM Player p LEFT JOIN Appearance a ON p.playerId = a.playerId WHERE a.playerId IS NULL ORDER BY p.playerId;

-- Question 2: Broken Queries Analysis

-- Query a) Missing GROUP BY
-- Original: SELECT c.courseId, c.title, COUNT(*) AS enrollments FROM Course c JOIN Enrollment e USING (courseId);
-- Issue: Missing GROUP BY clause
-- Fixed: SELECT c.courseId, c.title, COUNT(*) AS enrollments FROM Course c JOIN Enrollment e USING (courseId) GROUP BY c.courseId, c.title;

-- Query b) NULL handling issue
-- Original: SELECT * FROM Enrollment e WHERE e.grade NOT IN (SELECT grade FROM Enrollment);
-- Issue: NOT IN with NULLs returns unexpected results
-- Fixed: SELECT * FROM Enrollment WHERE grade IS NULL;

-- Query c) Wrong ORDER BY position
-- Original: SELECT e.studentId, COUNT(*) AS n ORDER BY n DESC FROM Enrollment e;
-- Issue: ORDER BY before FROM, missing GROUP BY
-- Fixed: SELECT e.studentId, COUNT(*) AS n FROM Enrollment e GROUP BY e.studentId ORDER BY n DESC;

-- Query d) Underscore wildcard
-- Original: SELECT studentId, email FROM Student WHERE email LIKE '%_%';
-- Issue: Underscore matches any character in LIKE
-- Fixed: SELECT studentId, email FROM Student WHERE email LIKE '%\_%';

-- Query e) Wrong join condition
-- Original: SELECT s.name, c.title FROM Student s JOIN Course c ON s.studentId = c.courseId;
-- Issue: Joining studentId to courseId is wrong
-- Fixed: SELECT s.name, c.title FROM Student s JOIN Enrollment e ON s.studentId = e.studentId JOIN Course c ON e.courseId = c.courseId;

-- Query f) Alias in WHERE clause
-- Original: SELECT e.courseId, COUNT(*) AS num FROM Enrollment e WHERE num >= 2 GROUP BY e.courseId;
-- Issue: Cannot use alias in WHERE, need HAVING
-- Fixed: SELECT e.courseId, COUNT(*) AS num FROM Enrollment e GROUP BY e.courseId HAVING COUNT(*) >= 2;

-- Query g) HAVING without GROUP BY
-- Original: SELECT studentId, courseId, grade FROM Enrollment HAVING grade = 'A';
-- Issue: HAVING requires GROUP BY
-- Fixed: SELECT studentId, courseId, grade FROM Enrollment WHERE grade = 'A';

-- Query h) NULL comparison with =
-- Original: SELECT * FROM Enrollment WHERE grade = NULL;
-- Issue: Cannot use = with NULL
-- Fixed: SELECT * FROM Enrollment WHERE grade IS NULL;

-- Query i) Missing subquery alias
-- Original: SELECT s.studentId, s.name FROM Student s JOIN (SELECT studentId, COUNT(*) AS n FROM Enrollment GROUP BY studentId) ON s.studentId = t.studentId WHERE t.n >= 2;
-- Issue: Subquery needs alias
-- Fixed: SELECT s.studentId, s.name FROM Student s JOIN (SELECT studentId, COUNT(*) AS n FROM Enrollment GROUP BY studentId HAVING COUNT(*) >= 2) AS t ON s.studentId = t.studentId;

-- Query j) Wrong JOIN type
-- Original: SELECT s.studentId, s.name, c.title FROM Student s RIGHT JOIN Enrollment e ON s.studentId = e.studentId LEFT JOIN Course c ON e.courseId = c.courseId;
-- Issue: RIGHT JOIN only shows students with enrollments
-- Fixed: SELECT s.studentId, s.name, c.title FROM Student s LEFT JOIN Enrollment e ON s.studentId = e.studentId LEFT JOIN Course c ON e.courseId = c.courseId;
