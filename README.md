# ✈️ AeroTech - Sistema de Reserva de Vuelos

AeroTech es un sistema integral para la gestión y reserva de vuelos que consta de una aplicación móvil/escritorio desarrollada en **Flutter**, una API REST en **Flask (Python)** y una base de datos segura y robusta en **PostgreSQL (Supabase)**.

El sistema destaca por la implementación de **control de concurrencia avanzado a nivel de base de datos**, asegurando transacciones atómicas y previniendo la duplicación o sobre-reserva de asientos en entornos de alta demanda.

---

## 🏗️ Arquitectura y Stack Tecnológico

El proyecto está organizado en una arquitectura desacoplada:

*   **Frontend**: [Flutter](https://flutter.dev/) (Dart) - Aplicación multiplataforma (Android, iOS, Desktop, Web).
*   **Backend**: [Flask](https://flask.palletsprojects.com/) (Python) - API REST para la lógica de negocio y validación de tokens de autenticación.
*   **Base de Datos**: [Supabase](https://supabase.com/) / [PostgreSQL](https://www.postgresql.org/) - Almacenamiento relacional con procedimientos almacenados, claves foráneas y restricciones de unicidad.
*   **Protocolo de Conexión**: Conexión directa a PostgreSQL mediante `psycopg` (driver nativo de PostgreSQL para Python).

---

## ⚡ Control de Concurrencia (Concurrency Control)

En sistemas de reserva, la concurrencia es crítica. Si múltiples usuarios intentan reservar el mismo asiento al mismo tiempo, podría ocurrir una **doble reserva** (Double Booking). AeroTech resuelve esto implementando **Bloqueo Pesimista (Pessimistic Locking)** y control transaccional estricto directamente en el motor de base de datos.

### 1. Bloqueo a Nivel de Fila (`FOR UPDATE`)
Cuando un usuario inicia una reserva, se invoca la función segura `crear_reserva_asientos_segura` en PostgreSQL. Esta función ejecuta:
```sql
SELECT v.precio, v.asientos_disponibles
INTO v_precio, v_asientos_disponibles
FROM vuelos v
WHERE v.id = p_vuelo_id AND v.estado = TRUE
FOR UPDATE;
```
La cláusula `FOR UPDATE` bloquea la fila del vuelo en la tabla `vuelos`, impidiendo que otras transacciones concurrentes modifiquen sus asientos disponibles hasta que la transacción actual finalice (con un `COMMIT` o `ROLLBACK`).

### 2. Bloqueo de Asientos Específicos
Para evitar que dos usuarios reserven exactamente el mismo número de asiento en el mismo vuelo:
```sql
SELECT COUNT(*)
INTO v_total_asientos_disponibles
FROM asientos_vuelo av
WHERE av.vuelo_id = p_vuelo_id
  AND av.numero_asiento = ANY(p_asientos)
  AND av.estado = 'DISPONIBLE'
FOR UPDATE;
```
Esto bloquea las filas de los asientos correspondientes en `asientos_vuelo`. Si otra transacción intenta consultar o modificar estos mismos asientos mientras tanto, quedará en espera estructurada hasta que se libere el bloqueo, garantizando consistencia absoluta.

### 3. Versionamiento de Datos (Optimistic Control Helper)
La tabla `vuelos` cuenta con una columna `version` que se incrementa automáticamente en cada actualización, permitiendo auditoría y control adicional sobre los cambios del estado de los vuelos.

### 4. Pruebas de Estrés y Concurrencia
El proyecto incluye un script de prueba automatizado en [backend_flask/tests/prueba_concurrencia_reservas.py](file:///c:/Users/ASUS/OneDrive/Escritorio/FlutterAppVuelos/backend_flask/tests/prueba_concurrencia_reservas.py). Este script:
*   Utiliza `ThreadPoolExecutor` de Python para lanzar **20 hilos concurrentes** de manera simultánea.
*   Cada hilo simula a un usuario iniciando sesión y tratando de reservar un asiento en el mismo vuelo al mismo milisegundo.
*   **Resultado esperado**: La base de datos procesa en orden secuencial bloqueando las filas, permitiendo únicamente las reservas que no superan el stock de asientos disponibles y rechazando de forma segura las peticiones excedentes con códigos de error controlados (`400 Bad Request` / `RAISE EXCEPTION`), sin dejar datos inconsistentes ni permitir sobreventa.

---

## 📂 Estructura del Proyecto

```bash
FlutterAppVuelos/
├── app_aerea/             # Aplicación Frontend en Flutter (Dart)
│   ├── lib/
│   │   ├── pages/         # Vistas (Login, Registro, Vuelos, Asientos, Reservas, Admin)
│   │   ├── services/      # Cliente HTTP para conectar con la API Flask
│   │   ├── models/        # Modelos de datos para mapeo JSON
│   │   └── widgets/       # Componentes visuales reutilizables
│   └── pubspec.yaml       # Dependencias de Flutter
├── backend_flask/         # API REST Backend en Python
│   ├── app.py             # Enrutador y endpoints de la API Flask
│   ├── services/          # Lógica de negocio (auth, vuelos, reservas, asientos)
│   ├── database.py        # Configuración del pool de conexiones PostgreSQL
│   ├── tests/             # Scripts de pruebas unitarias y de concurrencia
│   └── requirements.txt   # Dependencias de Python
└── database/              # Scripts de base de datos
    └── supabase_schema.sql # Esquema SQL completo y funciones PL/pgSQL
```

---

## 🚀 Instalación y Configuración

### 1. Configuración de la Base de Datos (Supabase/PostgreSQL)
1. Crea un proyecto en [Supabase](https://supabase.com/).
2. Dirígete al editor SQL (*SQL Editor*) de tu consola Supabase.
3. Copia y ejecuta el contenido del script [database/supabase_schema.sql](file:///c:/Users/ASUS/OneDrive/Escritorio/FlutterAppVuelos/database/supabase_schema.sql). Esto creará las tablas necesarias, insertará vuelos de prueba e instalará las funciones transaccionales seguras.

### 2. Configuración del Backend (Flask)
1. Navega al directorio del backend:
   ```bash
   cd backend_flask
   ```
2. Crea un entorno virtual e instala las dependencias:
   ```bash
   python -m venv venv
   source venv/Scripts/activate  # En Windows: venv\Scripts\activate
   pip install -r requirements.txt
   ```
3. Configura las variables de entorno creando un archivo `.env` en `backend_flask/` con los siguientes datos:
   ```env
   DB_HOST=tu_host_supabase.pooler.supabase.com
   DB_NAME=postgres
   DB_USER=postgres
   DB_PASSWORD=tu_contraseña_segura
   DB_PORT=6543
   JWT_SECRET=tu_clave_secreta_jwt
   ```
4. Inicia el servidor de desarrollo:
   ```bash
   python app.py
   ```
   La API estará disponible en `http://localhost:5000`.

### 3. Configuración del Frontend (Flutter)
1. Navega al directorio de la app:
   ```bash
   cd app_aerea
   ```
2. Descarga los paquetes de Flutter:
   ```bash
   flutter pub get
   ```
3. Ejecuta la aplicación en tu simulador o dispositivo físico:
   ```bash
   flutter run
   ```

---

## 🛠️ Funcionalidades del Sistema

### 👤 Portal del Cliente
*   **Autenticación segura**: Registro e inicio de sesión con encriptación de contraseñas (hash) y tokens JWT expiables.
*   **Búsqueda interactiva**: Filtros por ciudades de origen, destino y rangos de fecha de vuelo.
*   **Reserva interactiva de Asientos**: Visualización en tiempo real del mapa de asientos asignados al vuelo. Selección libre de asientos disponibles.
*   **Historial y Acciones**: Listado detallado de reservas realizadas con su código único de confirmación y opción para **cancelar reservas** (liberando automáticamente los asientos y devolviendo el cupo al vuelo).

### 👑 Portal del Administrador
*   **Creación de Vuelos**: Permite ingresar nuevas aerolíneas, rutas, horarios, precios y capacidad total de asientos.
*   **Edición y Control**: Actualización en tiempo real de los datos del vuelo.
*   **Generación Automatizada**: El backend crea de forma dinámica la distribución física de asientos individuales al dar de alta un vuelo.
