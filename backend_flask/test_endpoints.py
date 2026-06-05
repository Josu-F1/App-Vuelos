import requests

# Test seats
try:
    res = requests.get("http://localhost:5000/api/vuelos/1/asientos")
    print("Asientos:", res.status_code, res.json())
except Exception as e:
    print("Error asientos:", e)

# Test reservations (needs token)
try:
    # First login to get token
    login_data = {"usuario": "marlon", "password": "123"}
    login_res = requests.post("http://localhost:5000/api/auth/login", json=login_data)
    token = login_res.json().get("access_token")
    
    headers = {"Authorization": f"Bearer {token}"}
    res_reservas = requests.get("http://localhost:5000/api/reservas", headers=headers)
    print("Reservas:", res_reservas.status_code, res_reservas.json())
except Exception as e:
    print("Error reservas:", e)
