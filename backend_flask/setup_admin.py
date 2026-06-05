import sys
import os
sys.path.append(os.path.dirname(os.path.abspath(__file__)))

from database import Database
from utils.seguridad import Seguridad

conexion = Database.obtener_conexion()
cursor = conexion.cursor()

try:
    # Set all users to NOT be admin
    cursor.execute("UPDATE usuarios SET is_admin = FALSE;")
    
    # Check if admin user exists
    cursor.execute("SELECT id FROM usuarios WHERE usuario = 'admin';")
    admin_user = cursor.fetchone()
    
    if admin_user:
        # Update existing admin user
        cursor.execute("UPDATE usuarios SET is_admin = TRUE WHERE usuario = 'admin';")
        print("El usuario 'admin' ya existía y fue configurado como administrador exclusivo.")
    else:
        # Create admin user
        password_hash = Seguridad.generar_hash("admin")
        cursor.execute("""
            INSERT INTO usuarios (usuario, password_hash, nombre_completo, correo, cedula, is_admin)
            VALUES ('admin', %s, 'Administrador del Sistema', 'admin@aerotech.com', '0000000000', TRUE)
        """, (password_hash,))
        print("Se creó la cuenta 'admin' con contraseña 'admin' como administrador exclusivo.")
        
    conexion.commit()
except Exception as e:
    import traceback
    traceback.print_exc()
finally:
    cursor.close()
    conexion.close()
