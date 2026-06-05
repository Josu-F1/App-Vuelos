import psycopg
from database import Database

try:
    conexion = Database.obtener_conexion()
    cursor = conexion.cursor()
    cursor.execute("SELECT table_name FROM information_schema.tables WHERE table_schema = 'public';")
    tables = cursor.fetchall()
    print("Tablas en la base de datos:")
    for table in tables:
        print(f"- {table[0]}")
    cursor.close()
    conexion.close()
except Exception as e:
    print(f"Error: {e}")
