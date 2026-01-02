# SQL Homework Part 2: Natural Language to SQL (NL2SQL) Comparison

**Course:** CS 4354 - Concepts of Database Systems  
**Author:** Max Heitzman (John Heitzman)  
**Assignment:** Homework 2 Part 2  
**R-Number:** R11626572

## 📋 Overview

This assignment implements a Natural Language to SQL (NL2SQL) comparison system that evaluates how well different Large Language Models (LLMs) can convert natural language questions into SQL queries. The system tests multiple models on the SoccerHub database and compares their accuracy.

## 🎯 Learning Objectives

- Understand NL2SQL task and its challenges
- Compare different LLM models for SQL generation
- Evaluate SQL query correctness automatically
- Handle edge cases in SQL execution and result comparison
- Analyze model performance and error patterns

## 🔧 Technical Implementation

### Architecture

The system consists of several key components:

1. **Database Schema Extraction**: Automatically extracts schema from MySQL database
2. **LLM Integration**: Uses LangChain with Ollama to interface with LLMs
3. **SQL Generation**: Prompts LLMs to generate SQL from natural language
4. **SQL Execution**: Executes generated SQL and extracts results
5. **Result Comparison**: Compares generated results with gold standard answers
6. **Performance Analysis**: Generates CSV reports with accuracy metrics

### Models Tested

- **gpt-oss:20b** - GPT-based open-source model (20B parameters)
- **llama3.1:8b** - Llama 3.1 model (8B parameters)

### Key Features

- **Automatic Schema Extraction**: Uses SQLAlchemy inspector to get table structures and foreign keys
- **SQL Cleaning**: Removes markdown formatting, code fences, and extracts clean SQL
- **Error Handling**: Catches and reports SQL execution errors
- **Flexible Comparison**: Handles both integer and floating-point results with epsilon comparison
- **Batch Processing**: Processes multiple questions across multiple models
- **CSV Export**: Generates detailed results in CSV format for analysis

## 📁 Files

- `nl2sql_compare.py` - Main comparison script
- `expected.jsonl` - Expected answers in JSONL format (question ID, question, gold SQL, gold value)
- `results.csv` - Generated results with accuracy metrics
- `OverallObservations.docx` - Analysis and observations document

## 🚀 Usage

### Prerequisites

```bash
pip install sqlalchemy mysql-connector-python langchain-ollama langchain-core
```

### Database Setup

Ensure the SoccerHub database from Part 1 is set up and accessible:

```bash
mysql -u root -p
USE soccerhub;
```

### Configuration

Edit the database connection settings in `nl2sql_compare.py`:

```python
DB_USER = "root"
DB_PASSWORD = ""  # Your MySQL password
DB_HOST = "localhost"
DB_PORT = "3306"
DB_NAME = "soccerhub"
```

### Running the Comparison

```bash
python nl2sql_compare.py
```

The script will:
1. Connect to the database
2. Extract the schema
3. Load expected answers from `expected.jsonl`
4. For each model and question:
   - Generate SQL from natural language
   - Execute the SQL
   - Compare with gold standard
   - Record results
5. Save results to `results.csv`

## 📊 Expected Answers Format

The `expected.jsonl` file should contain one JSON object per line:

```json
{"qid": "1", "question": "How many teams are there?", "gold_sql": "SELECT COUNT(*) FROM Team;", "gold_value": 6}
{"qid": "2", "question": "What is the total number of goals scored?", "gold_sql": "SELECT SUM(goals) FROM Appearance;", "gold_value": 15}
```

## 🔍 Key Functions

### `get_database_schema(engine) -> str`
Extracts complete database schema including:
- Table names
- Column names and types
- Foreign key relationships

### `create_prompt_template() -> ChatPromptTemplate`
Creates a prompt template that:
- Provides database schema context
- Asks for SQL query generation
- Specifies output format requirements

### `clean_sql_output(text: str) -> str`
Cleans LLM output to extract SQL:
- Removes markdown code fences (```sql, ```)
- Extracts SELECT statements
- Handles missing semicolons
- Normalizes whitespace

### `execute_sql(engine, sql: str) -> Tuple[Optional[float], Optional[str]]`
Executes SQL and extracts result:
- Returns first column value as float
- Handles NULL values
- Catches and reports errors

### `compare_results(generated_value, gold_value, epsilon=0.001) -> bool`
Compares results with tolerance:
- Integer comparison for whole numbers
- Floating-point comparison with epsilon
- Handles NULL values

## 📈 Results Analysis

The `results.csv` file contains:
- Question ID and prompt
- Model name
- Generated SQL
- Generated value
- Gold value
- Error messages (if any)
- Correctness flag

### Metrics to Analyze

- **Accuracy**: Percentage of correct queries per model
- **Error Types**: SQL syntax errors, execution errors, wrong results
- **Model Comparison**: Which model performs better on different question types
- **Common Failures**: Patterns in incorrect queries

## 🎓 Learning Outcomes

- ✅ Implemented NL2SQL evaluation system
- ✅ Compared multiple LLM models for SQL generation
- ✅ Automated SQL execution and result comparison
- ✅ Handled edge cases (NULL values, errors, type conversion)
- ✅ Generated performance analysis reports
- ✅ Understood challenges in NL2SQL task

## 🐛 Common Issues & Solutions

### Issue: Model generates markdown-formatted SQL
**Solution**: `clean_sql_output()` function removes markdown and extracts SQL

### Issue: Model generates explanations with SQL
**Solution**: Regex extraction finds first SELECT statement

### Issue: Floating-point comparison precision
**Solution**: Epsilon-based comparison handles small differences

### Issue: NULL values in results
**Solution**: Explicit NULL checking before comparison

## 📚 Key Concepts

### NL2SQL Challenges
- **Schema Understanding**: Model must understand table relationships
- **Query Complexity**: Handling JOINs, aggregations, subqueries
- **Ambiguity**: Natural language can be ambiguous
- **SQL Syntax**: Must generate valid SQL syntax

### Evaluation Metrics
- **Exact Match**: Generated SQL matches gold SQL exactly
- **Result Match**: Generated SQL produces same result (more flexible)
- **Execution Success**: SQL executes without errors

### LLM Considerations
- **Temperature**: Set to 0 for deterministic results
- **Prompt Engineering**: Clear instructions improve accuracy
- **Context Window**: Schema size affects performance
- **Model Size**: Larger models generally perform better

## 📖 References

- LangChain Documentation: https://python.langchain.com/
- SQLAlchemy Documentation: https://docs.sqlalchemy.org/
- Ollama Models: https://ollama.ai/
- NL2SQL Research: Text-to-SQL task in NLP

---

*This assignment demonstrates understanding of NL2SQL evaluation, LLM integration, and automated SQL testing systems.*

