from database import Database

conexion = Database.obtener_conexion()
cursor = conexion.cursor()

cursor.execute("""
CREATE OR REPLACE FUNCTION crear_reserva_asientos_segura(
    p_usuario_id BIGINT,
    p_vuelo_id BIGINT,
    p_asientos TEXT[]
) RETURNS TABLE (
    reserva_id BIGINT,
    codigo_reserva VARCHAR(50),
    total NUMERIC(10,2),
    estado VARCHAR(20)
) AS $$
DECLARE
    v_precio NUMERIC(10,2);
    v_cantidad_asientos INT;
    v_asientos_disponibles INT;
    v_total NUMERIC(10,2);
    v_reserva_id BIGINT;
    v_codigo VARCHAR(50);
    v_total_asientos_encontrados INT;
    v_total_asientos_disponibles INT;
BEGIN
    v_cantidad_asientos := array_length(p_asientos, 1);

    IF v_cantidad_asientos IS NULL OR v_cantidad_asientos <= 0 THEN
        RAISE EXCEPTION 'Debe seleccionar al menos un asiento';
    END IF;

    -- Bloquear el vuelo
    SELECT v.precio, v.asientos_disponibles
    INTO v_precio, v_asientos_disponibles
    FROM vuelos v
    WHERE v.id = p_vuelo_id
      AND v.estado = TRUE
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Vuelo no encontrado o inactivo';
    END IF;

    IF v_asientos_disponibles < v_cantidad_asientos THEN
        RAISE EXCEPTION 'No existen asientos suficientes disponibles';
    END IF;

    -- Bloquear los asientos directamente y contar cuÃ¡ntos se bloquearon
    WITH bloqueados AS (
        SELECT av.id, av.estado AS asiento_estado
        FROM asientos_vuelo av
        WHERE av.vuelo_id = p_vuelo_id
          AND av.numero_asiento = ANY(p_asientos)
        FOR UPDATE
    )
    SELECT COUNT(*), SUM(CASE WHEN b.asiento_estado = 'DISPONIBLE' THEN 1 ELSE 0 END)
    INTO v_total_asientos_encontrados, v_total_asientos_disponibles
    FROM bloqueados b;

    IF v_total_asientos_encontrados <> v_cantidad_asientos THEN
        RAISE EXCEPTION 'Uno o más asientos no existen para este vuelo';
    END IF;

    IF v_total_asientos_disponibles <> v_cantidad_asientos THEN
        RAISE EXCEPTION 'Uno o más asientos ya no están disponibles';
    END IF;

    v_total := v_precio * v_cantidad_asientos;
    v_codigo := 'RES-' || TO_CHAR(NOW(), 'YYYYMMDDHH24MISSMS') || '-' || p_usuario_id;

    INSERT INTO reservas (
        usuario_id,
        vuelo_id,
        codigo_reserva,
        cantidad_asientos,
        total,
        estado
    )
    VALUES (
        p_usuario_id,
        p_vuelo_id,
        v_codigo,
        v_cantidad_asientos,
        v_total,
        'ACTIVA'
    )
    RETURNING id INTO v_reserva_id;

    UPDATE asientos_vuelo av
    SET estado = 'RESERVADO',
        reserva_id = v_reserva_id
    WHERE av.vuelo_id = p_vuelo_id
      AND av.numero_asiento = ANY(p_asientos);

    UPDATE vuelos v
    SET asientos_disponibles = v.asientos_disponibles - v_cantidad_asientos,
        version = v.version + 1
    WHERE v.id = p_vuelo_id;

    RETURN QUERY
    SELECT 
        v_reserva_id,
        v_codigo,
        v_total,
        'ACTIVA'::VARCHAR;
END;
$$ LANGUAGE plpgsql;
""")
conexion.commit()
cursor.close()
conexion.close()
print("Function updated successfully")
