from services.vuelo_service import VueloService

service = VueloService()
try:
    vuelos = service.buscar_vuelos(origen="Quito", destino="Guayaquil", fecha="2026-06-10")
    print(vuelos)
except Exception as e:
    import traceback
    traceback.print_exc()
