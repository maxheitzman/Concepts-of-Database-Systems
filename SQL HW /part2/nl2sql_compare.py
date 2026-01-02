#!/usr/bin/env python3
"""
John Heitzman R11626572
CS 4354 Homework 2 Part 2
"""
import json
import re
import time
import csv
from typing import Dict, List, Optional, Tuple
from pathlib import Path
from sqlalchemy import create_engine, text, inspect
from langchain_ollama import ChatOllama
from langchain_core.prompts import ChatPromptTemplate

#The database connection settings
DB_USER = "root"
DB_PASSWORD = ""  #means no password
DB_HOST = "localhost"
DB_PORT = "3306"
DB_NAME = "soccerhub"

DATABASE_URI = f"mysql+mysqlconnector://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}"

#moodel configuration
MODELS = ["gpt-oss:20b", "llama3.1:8b"]
TEMPERATURE = 0

#file paths
EXPECTED_ANSWERS_PATH = Path("expected_answers.jsonl")
RESULTS_CSV_PATH = Path("results.csv")


#getting the database schema
def get_database_schema(engine) -> str:
    inspector = inspect(engine)
    schema_parts = []
    
    for table_name in inspector.get_table_names():
        schema_parts.append(f"Table: {table_name}")
        columns = inspector.get_columns(table_name)
        for col in columns:
            schema_parts.append(f"  - {col['name']}: {col['type']}")
        
        #getting foreign keys if they exist
        fks = inspector.get_foreign_keys(table_name)
        if fks:
            schema_parts.append("  Foreign Keys:")
            for fk in fks:
                schema_parts.append(f"    - {fk['constrained_columns']} -> {fk['referred_table']}({fk['referred_columns']})")
    
    return "\n".join(schema_parts)

#creating the prompt template
def create_prompt_template() -> ChatPromptTemplate:
    template = """You are a SQL expert. Given a database schema and a natural language question, 
generate a MySQL SELECT statement that answers the question.

Database Schema:
{schema}

Question: {question}

Instructions:
1. Output ONLY a single MySQL SELECT statement
2. Do NOT include any explanations, markdown formatting, or code fences
3. The query should return exactly one number (scalar result)
4. Use proper MySQL syntax
5. End the statement with a semicolon

SQL Query:"""
    
    return ChatPromptTemplate.from_messages([
        ("system", "You are a SQL expert assistant."),
        ("human", template)
    ])


#just cleaning the output
def clean_sql_output(text: str) -> str:
    #reemoves markdown code blocks
    text = re.sub(r'```sql\s*', '', text, flags=re.IGNORECASE)
    text = re.sub(r'```\s*', '', text)
    text = re.sub(r'`', '', text)
    
    #finding the sql statement (typically starts with SELECT and ends with ;)
    #looking for the first SELECT statement
    match = re.search(r'(SELECT.*?;)', text, re.IGNORECASE | re.DOTALL)
    if match:
        sql = match.group(1).strip()
    else:
        #if no semicolon try to find SELECT and take until end or newline
        match = re.search(r'(SELECT.*?)(?:\n\n|\Z)', text, re.IGNORECASE | re.DOTALL)
        if match:
            sql = match.group(1).strip()
            if not sql.endswith(';'):
                sql += ';'
        else:
            sql = text.strip()
    
    #cleaning up whitespace
    sql = re.sub(r'\s+', ' ', sql)
    sql = sql.strip()
    
    return sql

#executing the sql and returning the result
def execute_sql(engine, sql: str) -> Tuple[Optional[float], Optional[str]]:
    try:
        with engine.connect() as conn:
            result = conn.execute(text(sql))
            row = result.fetchone()
            if row is None:
                return None, "Query returned no rows"
            
            #getas the first column value
            value = row[0]
            #converting to float if it's a number
            if isinstance(value, (int, float)):
                return float(value), None
            elif value is None:
                return None, "Result is NULL"
            else:
                #trying to convert string to number
                try:
                    return float(value), None
                except (ValueError, TypeError):
                    return None, f"Cannot convert result to number: {value}"
    except Exception as e: #if there is an error return none and the error message
        return None, str(e)


#comparing the results
def compare_results(generated_value: Optional[float], gold_value: Optional[float], epsilon: float = 0.001) -> bool:

    if generated_value is None or gold_value is None:
        return False
    
    #Check if both are integers (or close to integers)
    if abs(generated_value - round(generated_value)) < epsilon and \
       abs(gold_value - round(gold_value)) < epsilon:
        # Integer comparison
        return int(round(generated_value)) == int(round(gold_value))
    else:
        #floatin the comparison with epsilon
        return abs(generated_value - gold_value) < epsilon


#loading the expected answers
def load_expected_answers(file_path: Path) -> Dict[str, Dict]:
    expected = {}
    if not file_path.exists():
        print(f"Warning: {file_path} does not exist. Creating empty expected answers.")
        return expected
    with open(file_path, 'r') as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            data = json.loads(line)
            qid = data['qid']
            expected[qid] = data
    return expected


def process_question(model_name: str, llm: ChatOllama, engine, schema: str, qid: str, question: str, expected_data: Dict) -> Dict:
    print(f"\nProcessing {model_name} - Q{qid}: {question}")
    
    #Generate theSQL
    prompt_template = create_prompt_template()
    prompt = prompt_template.format_messages(schema=schema, question=question)
    
    try:
        response = llm.invoke(prompt)
        generated_sql_raw = response.content
        
        #Cleaning the SQL
        generated_sql = clean_sql_output(generated_sql_raw)
        print(f"Generated SQL: {generated_sql}")
        if not generated_sql or not generated_sql.strip():
            generated_sql = ""
            generated_value = None
            error = "No SQL statement could be extracted from model output"
            is_correct = False
            #retunring results
            return {
                'qid': qid,
                'prompt': question,
                'model': model_name,
                'generated_sql': generated_sql,
                'generated_value': generated_value,
                'gold_value': expected_data.get('gold_value'),
                'error': error,
                'is_correct': is_correct
            }
        #basic if error return error message
    except Exception as e:
        generated_sql = ""
        generated_value = None
        error = f"Error generating SQL: {str(e)}"
        is_correct = False
        return {
            'qid': qid,
            'prompt': question,
            'model': model_name,
            'generated_sql': generated_sql,
            'generated_value': generated_value,
            'gold_value': expected_data.get('gold_value'),
            'error': error,
            'is_correct': is_correct
        }
    #executing the generated SQL
    generated_value, error = execute_sql(engine, generated_sql)
    
    if error:
        print(f"Error executing generated SQL: {error}")
        is_correct = False
    else:
        print(f"Generated value: {generated_value}")
    
    #getting the gold value form the expected answers
    gold_value = expected_data.get('gold_value')
    
    #executing the gold SQL if provided (for verification)
    if 'gold_sql' in expected_data:
        gold_sql = expected_data['gold_sql']
        gold_value_executed, gold_error = execute_sql(engine, gold_sql)
        if gold_error:
            print(f"Warning: Error executing gold SQL: {gold_error}")
        elif gold_value_executed is not None:
            gold_value = gold_value_executed
    print(f"Gold value: {gold_value}")
    
    #comparing the results
    if error:
        is_correct = False
    else:
        is_correct = compare_results(generated_value, gold_value)
    print(f"Correct: {is_correct}")
    return {
        'qid': qid,
        'prompt': question,
        'model': model_name,
        'generated_sql': generated_sql,
        'generated_value': generated_value,
        'gold_value': gold_value,
        'error': error if error else '',
        'is_correct': is_correct
    }






def main():          
    print("=" * 80)
    print("Natural Language to SQL Translation Comparison Tool")
    print("=" * 80)
    
    # Initialize database connection
    print("\n[1] Initializing database connection...")
    try:
        engine = create_engine(DATABASE_URI, echo=False)
        # Test connection
        with engine.connect() as conn:
            conn.execute(text("SELECT 1"))
        print(f"Connected to database: {DB_NAME}")
    except Exception as e:
        print(f"Error connecting to database: {e}")
        print("\nPlease check your database credentials in the CONFIG BLOCK.")
        return
    
    #database schema
    print("\n[2] Retrieving database schema...")
    schema = get_database_schema(engine)
    print("Schema retrieved")
    print(f"\nSchema preview:\n{schema[:500]}...")
    
    #loading the expected answers
    print(f"\n[3] Loading expected answers from {EXPECTED_ANSWERS_PATH}...")
    expected_answers = load_expected_answers(EXPECTED_ANSWERS_PATH)
    print(f"Loaded {len(expected_answers)} expected answers")
    
    #quesiton set
    questions = {
        "1": "How many teams are in the database?",
        "2": "How many players are currently unattached (teamId is NULL)?",
        "3": "How many matches have been scheduled in total?",
        "4": "How many matches have not yet been played (both scores not recorded)?",
        "5": "How many distinct players have at least one appearance?",
        "6": "How many players have participated in two or more appearances?",
        "7": "What is the total number of goals scored by Real Madrid across all matches (home plus away)?"
    }
    #results list
    results = []
    
    #processing each model
    for model_name in MODELS:
        print(f"\n{'=' * 80}")
        print(f"Processing model: {model_name}")
        print(f"{'=' * 80}")
        
        llm = ChatOllama(
            model=model_name,
            temperature=TEMPERATURE
        )
        
        #processing each question
        for qid, question in questions.items():
            #checking if the expected answer exists
            if qid not in expected_answers:
                print(f"Warning: No expected answer for Q{qid}")
                expected_data = {}
            else:
                expected_data = expected_answers[qid]
            #processing the question through the process_question function
            result = process_question(
                model_name, llm, engine, schema, qid, question, expected_data
            )
            results.append(result)
            #brief sleep between calls
            time.sleep(1)
    
    #writing results to the CSV
    print(f"\n{'=' * 80}")
    print(f"[4] Writing results to {RESULTS_CSV_PATH}...")
    
    fieldnames = ['qid', 'prompt', 'model', 'generated_sql', 'generated_value', 
                  'gold_value', 'error', 'is_correct']
    
    with open(RESULTS_CSV_PATH, 'w', newline='', encoding='utf-8') as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        for result in results:
            writer.writerow(result)
    
    print(f"Results written to {RESULTS_CSV_PATH}")
    
    #summary of the results
    print(f"\n{'=' * 80}")
    print("SUMMARy")
    print(f"{'=' * 80}")
    
    for model in MODELS:
        model_results = [r for r in results if r['model'] == model]
        correct = sum(1 for r in model_results if r['is_correct'])
        total = len(model_results)
        print(f"{model}: {correct}/{total} correct ({100*correct/total:.1f}%)")
    
    print(f"\nProcessing complete.")
    print(f"  - Results: {RESULTS_CSV_PATH}")
    print(f"  - Expected answers: {EXPECTED_ANSWERS_PATH}")


if __name__ == "__main__":
    main()

