# Concepts of Database Systems - CS 4354

**Author:** Max Heitzman  
**Semester:** Fall 2025  
**Course:** CS 4354 - Concepts of Database Systems

## 📋 Course Overview

This repository contains assignments and projects from the Concepts of Database Systems course, covering relational database design, SQL querying, NoSQL databases, and modern database technologies.

## 🎯 Course Topics Covered

1. **Relational Database Design** - Normalization, ER diagrams, schema design
2. **SQL Fundamentals** - DDL, DML, complex queries, JOINs, aggregations
3. **SQL Advanced Topics** - Subqueries, window functions, transactions
4. **Natural Language to SQL (NL2SQL)** - LLM-based SQL generation
5. **NoSQL Databases** - MongoDB, document stores
6. **Database Case Studies** - Real-world database applications

## 📁 Repository Structure

```
Concepts of Database Systems/
├── README.md              # This file
├── SQL HW /              # SQL Homework Assignment
│   ├── part1/           # Part 1: Database Design & Queries
│   │   ├── README.md
│   │   ├── soccerhub_homework.sql
│   │   └── Homework  2 Part 1.pdf
│   └── part2/           # Part 2: NL2SQL Comparison
│       ├── README.md
│       ├── nl2sql_compare.py
│       ├── expected.jsonl
│       ├── results.csv
│       └── OverallObservations.docx
├── A1/                  # Assignment 1
│   └── [Assignment files]
├── HW 3.2/             # Homework 3.2 (MongoDB)
│   └── [MongoDB assignment files]
└── [Other course materials]
```

## 📚 Assignments

### SQL Homework Part 1: SoccerHub Database

**Topic:** Design and implement a relational database for soccer/football management

**Key Concepts:**
- Database schema design and normalization
- CREATE TABLE with constraints (PRIMARY KEY, FOREIGN KEY, UNIQUE, NOT NULL)
- Data insertion and manipulation
- Complex SQL queries (JOINs, aggregations, subqueries)
- Common SQL error identification and fixing

**See:** [SQL HW /part1/README.md](./SQL%20HW%20/part1/README.md)

### SQL Homework Part 2: NL2SQL Comparison

**Topic:** Evaluate Large Language Models for Natural Language to SQL conversion

**Key Concepts:**
- Natural Language to SQL (NL2SQL) task
- LLM integration with LangChain and Ollama
- Automated SQL execution and result comparison
- Performance evaluation and error analysis
- Model comparison (GPT-OSS vs Llama 3.1)

**See:** [SQL HW /part2/README.md](./SQL%20HW%20/part2/README.md)

### Homework 3.2: MongoDB - CampusConnect

**Topic:** Implement a NoSQL document database for a social media platform using MongoDB

**Key Concepts:**
- NoSQL document database design
- MongoDB collections and documents
- Nested documents and arrays
- CRUD operations in MongoDB
- Array update operators ($addToSet, $pull, $push)
- CSV data import
- Querying nested fields and arrays

**See:** [HW 3.2/README.md](./HW%203.2/README.md)

## 🔧 Technologies & Tools

- **MySQL** - Relational database management system
- **Python 3.8+** - Programming language
- **SQLAlchemy** - Python SQL toolkit and ORM
- **LangChain** - LLM application framework
- **Ollama** - Local LLM runtime
- **MongoDB** - NoSQL document database
- **MySQL Connector** - Python MySQL driver

## 📊 Database Systems Covered

### Relational Databases (SQL)
- **MySQL** - Primary RDBMS used in assignments
- Schema design and normalization
- Complex query optimization
- Transaction management

### NoSQL Databases
- **MongoDB** - Document-oriented database
- Document modeling
- Aggregation pipelines
- Query operations

## 🎓 Learning Progression

1. **Database Design** → ER diagrams, normalization, schema creation
2. **SQL Fundamentals** → Basic queries, JOINs, aggregations
3. **Advanced SQL** → Subqueries, window functions, complex queries
4. **NL2SQL** → Modern AI approaches to SQL generation
5. **NoSQL** → Document databases and alternative data models

## 💡 Key Insights

### Database Design Principles
- **Normalization**: Eliminate redundancy, ensure data integrity
- **Referential Integrity**: Foreign keys maintain relationships
- **Constraints**: PRIMARY KEY, FOREIGN KEY, UNIQUE, NOT NULL
- **Data Types**: Choose appropriate types for efficiency

### SQL Best Practices
- Use JOINs instead of subqueries when possible
- Proper indexing for performance
- Handle NULL values correctly
- Use transactions for data consistency

### NL2SQL Challenges
- Schema understanding is critical
- Ambiguity in natural language
- SQL syntax correctness
- Result accuracy vs. SQL similarity

## 📖 References

### Textbooks & Resources
- Database System Concepts (Silberschatz, Korth, Sudarshan)
- MySQL Documentation: https://dev.mysql.com/doc/
- MongoDB Documentation: https://docs.mongodb.com/

### Tools & Frameworks
- SQLAlchemy: https://docs.sqlalchemy.org/
- LangChain: https://python.langchain.com/
- Ollama: https://ollama.ai/

## 🚀 Getting Started

Each assignment has its own README with specific setup and usage instructions:

1. **SQL HW Part 1**: Set up MySQL database and run SQL scripts
2. **SQL HW Part 2**: Install Python dependencies and run NL2SQL comparison
3. **HW 3.2**: Set up MongoDB and run CampusConnect commands

## 📝 Notes

- All SQL code is tested on MySQL 8.0+
- Python code requires Python 3.8 or higher
- Database credentials should be configured before running scripts
- Large files (PDFs, datasets) may not be included in repository

---

*This repository demonstrates comprehensive understanding of database systems, from traditional relational databases to modern AI-powered query generation.*

