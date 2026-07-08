# 🏥 NeoClinic v4.0

Sistema de gestión clínica integral construido con **Flask + WebSockets**.
Implementa los 8 casos de uso del documento de Especificación de Requisitos (ERS, IEEE 830-1998):
pacientes, citas, historia clínica, laboratorio, farmacia, facturación, emergencias y
control de usuarios con permisos por rol (RBAC).

Diseño minimalista de inspiración clínica (estilo **Mayo Clinic**): **navegación superior
horizontal**, portada de bienvenida con descripción de la clínica y espacios para imágenes,
notificaciones y tablero de camas **en tiempo real**.

## 🆕 Novedades de esta versión

- 📊 **Dashboard con gráficos** (Chart.js): citas e ingresos de los últimos 7 días y ocupación de camas.
- 👤 **Mi perfil**: cada usuario actualiza sus datos y cambia su contraseña.
- 📄 **Exportación a PDF real** de comprobantes e historia clínica (reportlab).
- 🔎 **Buscador global** en la barra superior (pacientes, medicamentos, comprobantes, usuarios).
- 🪪 **Carnet del paciente con código QR** imprimible.
- 🔔 **Notificaciones más vivas**: sonido + campana animada al recibir avisos en tiempo real.
- ✅ **Validaciones amigables** en formularios (DNI, correo, campos obligatorios).
- 📑 **Paginación** en las tablas largas (pacientes, citas, comprobantes, laboratorio, auditoría, movimientos).
- 🎨 **Paleta refrescada**: tonos clínicos suaves (azul/menta/arena), menos blanco.

> **Funciona 100% sin internet:** Chart.js, Bootstrap, iconos y tipografías están
> incluidos localmente en `app/static/vendor/`. PDF y QR también funcionan offline
> (`reportlab`, `qrcode` en `requirements.txt`).

---

## ✨ Características

| Módulo | Funciones principales |
|--------|----------------------|
| **Pacientes (CU01)** | Registro con **autocompletado por DNI vía RENIEC**, búsqueda, edición, acompañantes, N° de historia automático |
| **Citas (CU02)** | Programar / reprogramar / cancelar con **verificación de disponibilidad** y notificación al paciente |
| **Historia Clínica (CU03)** | Consultas con diagnóstico **CIE-10**, evolución cronológica, **prescripción** y documentos adjuntos |
| **Laboratorio (CU04)** | Órdenes, registro de resultados y **aviso en tiempo real al médico**, reporte imprimible |
| **Farmacia (CU05)** | Inventario, **alertas de stock y vencimiento**, dispensación por receta (descuenta stock), movimientos |
| **Facturación (CU06)** | Boletas/facturas con **IGV**, pagos parciales, **SUNAT (simulado)**, reportes + exportación CSV |
| **Emergencias (CU07)** | Triaje (I–V), **tablero de camas en tiempo real**, hospitalización |
| **Usuarios y Accesos (CU08)** | Roles, permisos por módulo, habilitar/deshabilitar, **auditoría** |

---

## 🚀 Instalación (WSL / Ubuntu) — opción simple con SQLite

> Por defecto NeoClinic usa **SQLite**: no necesitas instalar ningún servidor de base de datos.

```bash
cd neoclinic
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt

cp .env.example .env        # (opcional) ajusta valores
python seed.py              # crea la base (neoclinic.db) + admin + catálogos
python run.py               # → http://localhost:5000
```

Abre **http://localhost:5000** en tu navegador.

### Acceso inicial
| | |
|---|---|
| **Correo** | `admin@neoclinic.pe` |
| **Contraseña** | `Admin1234!` |

Desde **Usuarios y Accesos** crea las cuentas reales del personal.

---

## 🐬 ¿Prefieres MySQL / MariaDB? (opcional)

1. Crea la base e importa el esquema:
   ```bash
   sudo mysql < schema.sql
   ```
2. En el `.env`, define la conexión:
   ```
   DATABASE_URL=mysql+pymysql://usuario:clave@localhost:3306/neoclinic?charset=utf8mb4
   ```
   > Si en MariaDB el usuario `root` usa `unix_socket`, crea un usuario dedicado:
   > ```sql
   > CREATE USER 'neoclinic'@'localhost' IDENTIFIED BY 'NeoClinic2024';
   > GRANT ALL PRIVILEGES ON neoclinic.* TO 'neoclinic'@'localhost';
   > FLUSH PRIVILEGES;
   > ```
3. `python run.py`

El `schema.sql` es compatible con MySQL 8.0 y MariaDB 10.2+.

### Migraciones de base de datos (Flask-Migrate)

Para cambiar la estructura de la base **sin perder datos**, el proyecto incluye Flask-Migrate (Alembic):

```bash
export FLASK_APP=run.py
flask db init        # solo la primera vez (crea la carpeta migrations/)
flask db migrate -m "descripcion del cambio"
flask db upgrade     # aplica los cambios
```

---

## 🖼️ Imágenes de la portada

La página de bienvenida tiene **espacios reservados para tus fotos**. Para colocarlas, guarda
tus imágenes con estos nombres dentro de **`app/static/img/`**:

| Archivo | Dónde aparece |
|---------|---------------|
| `nosotros.jpg` | Sección “Quiénes somos” |
| `ubicacion.jpg` | Sección “Dónde estamos” (foto de fachada o mapa) |
| `inst-1.jpg` · `inst-2.jpg` · `inst-3.jpg` | Galería “Nuestras instalaciones” |

No necesitas tocar el código: si el archivo existe, se muestra automáticamente; si no, verás
un recuadro guía indicando el nombre del archivo a colocar.

> Textos editables: el teléfono, la dirección y el correo de la portada están marcados con
> comentarios `<!-- EDITA … -->` en `app/templates/auth/login.html`.

---

## 🧱 Stack tecnológico

- **Backend:** Flask 3 (application factory + blueprints), SQLAlchemy, Flask-Login
- **Base de datos:** SQLite (por defecto) · MySQL/MariaDB (opcional)
- **Tiempo real:** Flask-SocketIO (modo *threading*)
- **Frontend:** Jinja2 + CSS propio + Bootstrap 5 (grid/modales) — assets locales (offline)
- **Integraciones:** RENIEC (consulta de DNI en vivo), SUNAT/SMS/correo (modo simulación)

---

## 🗄️ Sobre los datos precargados

El único “usuario/persona” precargado es el **administrador**. No se incluyen médicos ni
pacientes de ejemplo. Sí se precargan **datos de configuración** (no son personas):

- **Catálogo CIE-10** (diagnósticos frecuentes) — autocompletado en consultas.
- **Servicios y tarifas** (S/) — para la facturación.
- **Camas** (10 de emergencia + 10 de hospitalización) — para el tablero y la hospitalización.

---

## 🔌 Servicios externos

- **RENIEC:** consulta el DNI en vivo (`graphperu.daustinn.com`) para autocompletar pacientes.
- **SUNAT / SMS (Twilio) / correo:** funcionan en **modo simulación** por defecto. Para
  activarlos, pon `*_SIMULAR=0` en el `.env` y completa las credenciales.

> Las contraseñas se almacenan con **hash + salt** (Werkzeug), no en texto plano.

---

## 📁 Estructura

```
neoclinic/
├── app/
│   ├── __init__.py            # application factory
│   ├── extensions.py
│   ├── models/                # modelos (21 tablas)
│   ├── blueprints/            # un módulo por caso de uso
│   ├── services/              # RENIEC, notificaciones, SUNAT
│   ├── utils/                 # RBAC (permisos/decoradores), helpers
│   ├── socket_events.py       # eventos WebSocket en tiempo real
│   ├── static/
│   │   ├── css/style.css      # sistema de diseño
│   │   ├── js/app.js
│   │   └── img/               # ← coloca aquí las fotos de la portada
│   └── templates/             # vistas Jinja2 (navegación superior + portada)
├── schema.sql                 # esquema MySQL/MariaDB + datos de configuración
├── seed.py                    # inicializa la BD (SQLite o la que configures)
├── config.py
├── run.py
├── requirements.txt
└── .env.example
```

---

NeoClinic v4.0 · Hecho para el cuidado de la salud.
