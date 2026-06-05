from database import Database

conexion = Database.obtener_conexion()
cursor = conexion.cursor()

try:
    cursor.execute("""
        ALTER TABLE usuarios ADD COLUMN IF NOT EXISTS is_admin BOOLEAN DEFAULT FALSE;
    """)
    # Set the first user in the database as admin so the user can test
    cursor.execute("""
        UPDATE usuarios SET is_admin = TRUE WHERE id = (SELECT id FROM usuarios ORDER BY id LIMIT 1);
    """)
    conexion.commit()
    print("Migración completada. is_admin añadido y primer usuario seteado a admin.")
except Exception as e:
    import traceback
    traceback.print_exc()
finally:
    cursor.close()
    conexion.close()
