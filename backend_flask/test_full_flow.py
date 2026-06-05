import requests

BASE_URL = "http://127.0.0.1:5000"

def test_flow():
    print("=== STARTING FULL API FLOW TEST ===")
    
    # 1. Register a new user
    user_data = {
        "usuario": "test_user_flow",
        "password": "password123",
        "nombre_completo": "Test Flow User",
        "correo": "flow_user@test.com",
        "cedula": "1234567890"
    }
    
    print("\n1. Registering user...")
    res = requests.post(f"{BASE_URL}/api/usuarios/registro", json=user_data)
    print("Register Status:", res.status_code)
    print("Register Response:", res.json())
    
    # 2. Login
    login_data = {
        "usuario": "test_user_flow",
        "password": "password123"
    }
    print("\n2. Logging in...")
    res = requests.post(f"{BASE_URL}/api/auth/login", json=login_data)
    print("Login Status:", res.status_code)
    login_resp = res.json()
    print("Login Response:", login_resp)
    
    token = login_resp.get("token")
    if not token:
        print("Error: No token received!")
        return
        
    headers = {"Authorization": f"Bearer {token}"}
    
    # 3. Get flight lists
    print("\n3. Searching flights...")
    res = requests.get(f"{BASE_URL}/api/vuelos?origen=Quito&destino=Guayaquil", headers=headers)
    print("Get flights status:", res.status_code)
    vuelos = res.json()
    print("Get flights response:", vuelos)
    
    if not vuelos:
        print("Error: No flights found!")
        return
        
    vuelo_id = vuelos[0]["id"]
    print(f"Using flight ID: {vuelo_id}")
    
    # 4. Get seats for flight
    print(f"\n4. Listing seats for flight {vuelo_id}...")
    res = requests.get(f"{BASE_URL}/api/vuelos/{vuelo_id}/asientos", headers=headers)
    print("Get seats status:", res.status_code)
    seats = res.json()
    print(f"Found {len(seats)} seats. First few seats:")
    print(seats[:5])
    
    # Find a free seat
    free_seats = [s["numero_asiento"] for s in seats if s["estado"] == "DISPONIBLE"]
    if not free_seats:
        print("No free seats found!")
        return
    
    selected_seat = free_seats[0]
    print(f"Selected seat: {selected_seat}")
    
    # 5. Book seat
    print("\n5. Booking seats...")
    booking_data = {
        "vuelo_id": vuelo_id,
        "asientos": [selected_seat]
    }
    res = requests.post(f"{BASE_URL}/api/reservas/asientos", json=booking_data, headers=headers)
    print("Booking Status:", res.status_code)
    booking_resp = res.json()
    print("Booking Response:", booking_resp)
    
    # 6. List reservations
    print("\n6. Listing my reservations...")
    res = requests.get(f"{BASE_URL}/api/reservas/mis-reservas", headers=headers)
    print("List reservations status:", res.status_code)
    reservations = res.json()
    print("Reservations:", reservations)
    
    if not reservations:
        print("Error: No reservations found!")
        return
        
    reserva_id = reservations[0]["id"]
    
    # 7. Cancel reservation
    print(f"\n7. Canceling reservation {reserva_id}...")
    res = requests.put(f"{BASE_URL}/api/reservas/{reserva_id}/cancelar", headers=headers)
    print("Cancel reservation status:", res.status_code)
    print("Cancel response:", res.json())
    
    # 8. Check seats again to see if it is released
    print(f"\n8. Checking seats for flight {vuelo_id} again...")
    res = requests.get(f"{BASE_URL}/api/vuelos/{vuelo_id}/asientos", headers=headers)
    seats_after = res.json()
    target_seat_after = next(s for s in seats_after if s["numero_asiento"] == selected_seat)
    print(f"Seat {selected_seat} status after cancellation: {target_seat_after['estado']}")
    
    print("\n=== FULL API FLOW TEST COMPLETED ===")

if __name__ == "__main__":
    test_flow()
