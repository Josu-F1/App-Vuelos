from services.asiento_service import AsientoService
from services.auth_service import AuthService

# Supongamos usuario_id = 1, vuelo_id = 1, asiento = "1A"
asiento_service = AsientoService()

try:
    reserva = asiento_service.crear_reserva_con_asientos(1, 1, ["1A"])
    print("Éxito:", reserva)
except Exception as e:
    import traceback
    traceback.print_exc()
