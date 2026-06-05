from database import Database

conexion = Database.obtener_conexion()
cursor = conexion.cursor()
cursor.execute("SELECT column_name, data_type FROM information_schema.columns WHERE table_name = 'usuarios'")
for row in cursor.fetchall():
    print(row)
cursor.close()
conexion.close()
