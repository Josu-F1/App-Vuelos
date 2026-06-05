from database import Database
from psycopg.rows import dict_row

conexion = Database.obtener_conexion()
cursor = conexion.cursor(row_factory=dict_row)

cursor.execute("SELECT vuelo_id, count(*) FROM asientos_vuelo GROUP BY vuelo_id")
print(cursor.fetchall())
