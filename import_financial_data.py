import pandas as pd
import mysql.connector

# Read CSV file
file_path = r"E:\Financial_Intelligence_Project\Financial_Data_Validated.csv"
df = pd.read_csv(file_path)

connection = mysql.connector.connect(
    host="localhost",
    user="root",
    password="2504",
    database="financial_intelligence"
)

cursor = connection.cursor()

# Insert records
sql = """
INSERT INTO financial_data (
    company_name, financial_year, statement_type,
    financial_metric, amount, currency, unit,
    reporting_basis, source_document, source_page,
    validation_status
)
VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
"""

for row in df.itertuples(index=False, name=None):
    cursor.execute(sql, row)

connection.commit()

print("Records imported:", cursor.rowcount)

cursor.close()
connection.close()