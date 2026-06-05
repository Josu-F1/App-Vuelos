from database import Database
from psycopg.rows import dict_row

conexion = Database.obtener_conexion()
cursor = conexion.cursor(row_factory=dict_row)

cursor.execute("SELECT id, numero_asiento FROM asientos_vuelo WHERE vuelo_id = 1")
print(cursor.fetchall())
