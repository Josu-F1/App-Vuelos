from database import Database
from psycopg.rows import dict_row

conexion = Database.obtener_conexion()
cursor = conexion.cursor(row_factory=dict_row)

# Get flights without seats
cursor.execute("""
    SELECT v.id, v.asientos_disponibles
    FROM vuelos v
    LEFT JOIN asientos_vuelo av ON v.id = av.vuelo_id
    WHERE av.id IS NULL
""")
vuelos_sin_asientos = cursor.fetchall()

for vuelo in vuelos_sin_asientos:
    vuelo_id = vuelo['id']
    cantidad = vuelo['asientos_disponibles']
    
    print(f"Generando {cantidad} asientos para vuelo_id {vuelo_id}")
    
    # Generate seats like 1A, 1B, 1C, 1D, 2A, 2B...
    filas = (cantidad + 3) // 4
    columnas = ['A', 'B', 'C', 'D']
    
    asientos_a_insertar = []
    asiento_num = 1
    
    for f in range(1, filas + 1):
        for col in columnas:
            if asiento_num > cantidad:
                break
            numero_asiento = f"{f}{col}"
            asientos_a_insertar.append((vuelo_id, numero_asiento, "DISPONIBLE"))
            asiento_num += 1

    if asientos_a_insertar:
        cursor.executemany("""
            INSERT INTO asientos_vuelo (vuelo_id, numero_asiento, estado)
            VALUES (%s, %s, %s)
        """, asientos_a_insertar)

conexion.commit()
cursor.close()
conexion.close()
print("Asientos generados correctamente.")
