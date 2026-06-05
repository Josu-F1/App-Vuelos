from database import Database
from psycopg.rows import dict_row

conexion = Database.obtener_conexion()
cursor = conexion.cursor(row_factory=dict_row)

cursor.execute("""
    SELECT prosrc 
    FROM pg_proc 
    WHERE proname = 'crear_reserva_asientos_segura';
""")
print(cursor.fetchall())
