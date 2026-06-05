import requests
url = "http://localhost:5000/api/vuelos?origen=Quito&destino=Guayaquil&fecha=2026-06-10"
# We need to simulate a request with the token. Actually the token check passed!
# Because we see "sasdasdsad" and "None None" in the log, which means obtaining the token was successful.
# Let's hit the login endpoint first to get a token, then fetch flights.
login_data = {"usuario": "Marlon", "password": "123456"}
res = requests.post("http://localhost:5000/api/auth/login", json=login_data)
token = res.json().get("token")
print("Token:", token)
headers = {"Authorization": f"Bearer {token}"}
res = requests.get(url, headers=headers)
print("Status:", res.status_code)
print("Body:", res.text)
