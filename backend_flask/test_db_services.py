from services.asiento_service import AsientoService
from services.reserva_service import ReservaService

asiento_service = AsientoService()
reserva_service = ReservaService()

print("--- Asientos ---")
try:
    asientos = asiento_service.listar_asientos_por_vuelo(1)
    print("Asientos success:", len(asientos))
except Exception as e:
    import traceback
    traceback.print_exc()

print("--- Reservas ---")
try:
    reservas = reserva_service.listar_mis_reservas(1)
    print("Reservas success:", len(reservas))
except Exception as e:
    import traceback
    traceback.print_exc()
