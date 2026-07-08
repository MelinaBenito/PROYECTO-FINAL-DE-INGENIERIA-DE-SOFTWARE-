"""
Inicialización de la base de datos NeoClinic v4.0 (alternativa a schema.sql).

Crea las tablas y carga los datos iniciales:
  - Usuario administrador (admin@neoclinic.pe / Admin1234!)
  - Catálogo CIE-10, servicios/tarifas y camas (configuración del sistema)

Uso:
    python seed.py

Es idempotente: si ya existe el admin, no duplica los datos.
"""
from datetime import date
from app import create_app
from app.extensions import db
from app.models import Usuario, CIE10, Servicio, Cama, Rol

CIE10_DATA = [
    ("J00", "Rinofaringitis aguda (resfriado común)"), ("J02.9", "Faringitis aguda"),
    ("J03.9", "Amigdalitis aguda"), ("J01.9", "Sinusitis aguda"), ("J20.9", "Bronquitis aguda"),
    ("J18.9", "Neumonía, no especificada"), ("J45.9", "Asma, no especificada"),
    ("J44.9", "Enfermedad pulmonar obstructiva crónica"), ("J11", "Influenza"), ("U07.1", "COVID-19"),
    ("A09", "Diarrea y gastroenteritis de presunto origen infeccioso"),
    ("A15.0", "Tuberculosis pulmonar"), ("B82.9", "Parasitosis intestinal"), ("B86", "Escabiosis"),
    ("K29.7", "Gastritis, no especificada"), ("K30", "Dispepsia funcional"),
    ("K35.8", "Apendicitis aguda"), ("K02.9", "Caries dental"),
    ("I10", "Hipertensión esencial (primaria)"), ("I20.9", "Angina de pecho"),
    ("E11.9", "Diabetes mellitus tipo 2"), ("E66.9", "Obesidad"), ("E03.9", "Hipotiroidismo"),
    ("E78.5", "Hiperlipidemia, no especificada"),
    ("N39.0", "Infección de vías urinarias"), ("N18.9", "Enfermedad renal crónica"),
    ("D50.9", "Anemia por deficiencia de hierro"), ("M54.5", "Lumbago"), ("M25.5", "Dolor articular"),
    ("L20", "Dermatitis atópica"), ("H10.9", "Conjuntivitis"),
    ("R51", "Cefalea"), ("R50.9", "Fiebre, no especificada"), ("R10.4", "Dolor abdominal"),
    ("F41.9", "Trastorno de ansiedad"), ("F32.9", "Episodio depresivo"),
    ("Z00.0", "Examen médico general"), ("Z34", "Supervisión de embarazo normal"),
    ("O80", "Parto único espontáneo"), ("T14.9", "Traumatismo de región no especificada"),
]
SERVICIOS = [
    ("Consulta Médica General", "consulta", 50.00),
    ("Consulta Especializada", "consulta", 80.00),
    ("Examen de Laboratorio", "examen", 40.00),
    ("Curación / Tópico", "procedimiento", 30.00),
    ("Inyectable", "procedimiento", 15.00),
    ("Electrocardiograma", "procedimiento", 60.00),
]


def run():
    app = create_app()
    with app.app_context():
        print("Creando tablas…")
        db.create_all()

        if Usuario.query.filter_by(username="admin").first():
            print("El administrador ya existe. No se cargan datos nuevamente.")
            return

        print("Creando usuario administrador…")
        admin = Usuario(
            nombre_completo="Administrador del Sistema",
            username="admin", email="admin@neoclinic.pe",
            rol=Rol.ADMINISTRADOR, estado="activo",
        )
        admin.set_password("Admin1234!")
        db.session.add(admin)

        print("Cargando catálogo CIE-10…")
        for codigo, desc in CIE10_DATA:
            if not CIE10.query.filter_by(codigo=codigo).first():
                db.session.add(CIE10(codigo=codigo, descripcion=desc))

        print("Cargando servicios y tarifas…")
        for nombre, tipo, tarifa in SERVICIOS:
            db.session.add(Servicio(nombre=nombre, tipo=tipo, tarifa=tarifa))

        print("Cargando camas…")
        for i in range(1, 11):
            db.session.add(Cama(codigo=f"E-{i:02d}", area="emergencia", estado="disponible"))
        for i in range(1, 11):
            db.session.add(Cama(codigo=f"H-{i:02d}", area="hospitalizacion", estado="disponible"))

        db.session.commit()
        print("\n[OK] Base de datos inicializada.")
        print("     Acceso:  admin@neoclinic.pe  /  Admin1234!")


if __name__ == "__main__":
    run()
