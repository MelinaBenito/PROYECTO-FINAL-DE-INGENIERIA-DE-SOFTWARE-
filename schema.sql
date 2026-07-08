-- ============================================================
--  NeoClinic v4.0 - Esquema de base de datos (MySQL 8.0)
--  Generado desde los modelos SQLAlchemy (sincronía exacta).
--  Codificación: utf8mb4 · Motor: InnoDB
-- ============================================================

CREATE DATABASE IF NOT EXISTS neoclinic
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE neoclinic;

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS `camas`;
CREATE TABLE camas (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	codigo VARCHAR(20) NOT NULL, 
	area VARCHAR(30), 
	estado VARCHAR(20), 
	paciente_actual VARCHAR(120), 
	updated_at DATETIME, 
	PRIMARY KEY (id), 
	UNIQUE (codigo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `cie10`;
CREATE TABLE cie10 (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	codigo VARCHAR(10) NOT NULL, 
	descripcion VARCHAR(200) NOT NULL, 
	PRIMARY KEY (id), 
	UNIQUE (codigo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `medicamentos`;
CREATE TABLE medicamentos (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	nombre VARCHAR(120) NOT NULL, 
	presentacion VARCHAR(80), 
	stock INTEGER, 
	stock_minimo INTEGER, 
	precio NUMERIC(10, 2), 
	fecha_vencimiento DATE, 
	lote VARCHAR(40), 
	created_at DATETIME, 
	updated_at DATETIME, 
	PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `pacientes`;
CREATE TABLE pacientes (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	numero_historia VARCHAR(20) NOT NULL, 
	dni VARCHAR(15) NOT NULL, 
	nombres VARCHAR(80) NOT NULL, 
	apellido_paterno VARCHAR(60) NOT NULL, 
	apellido_materno VARCHAR(60), 
	fecha_nacimiento DATE, 
	sexo VARCHAR(15), 
	direccion VARCHAR(200), 
	telefono VARCHAR(20), 
	email VARCHAR(120),
	foto VARCHAR(255),
	tipo_seguro VARCHAR(20),
	created_at DATETIME, 
	updated_at DATETIME, 
	PRIMARY KEY (id), 
	UNIQUE (numero_historia), 
	UNIQUE (dni)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `servicios`;
CREATE TABLE servicios (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	nombre VARCHAR(120) NOT NULL, 
	tipo VARCHAR(40), 
	tarifa NUMERIC(10, 2), 
	PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `usuarios`;
CREATE TABLE usuarios (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	nombre_completo VARCHAR(150) NOT NULL, 
	username VARCHAR(60) NOT NULL, 
	email VARCHAR(120) NOT NULL, 
	password_hash VARCHAR(255) NOT NULL, 
	rol VARCHAR(30) NOT NULL, 
	especialidad VARCHAR(80), 
	telefono VARCHAR(20),
	foto VARCHAR(255),
	modulos JSON,
	estado VARCHAR(15) NOT NULL, 
	created_at DATETIME, 
	updated_at DATETIME, 
	PRIMARY KEY (id), 
	UNIQUE (username), 
	UNIQUE (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `acompanantes`;
CREATE TABLE acompanantes (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	paciente_id INTEGER NOT NULL, 
	nombre VARCHAR(120) NOT NULL, 
	parentesco VARCHAR(50), 
	telefono VARCHAR(20), 
	created_at DATETIME, 
	PRIMARY KEY (id), 
	FOREIGN KEY(paciente_id) REFERENCES pacientes (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `auditoria`;
CREATE TABLE auditoria (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	usuario_id INTEGER, 
	usuario_nombre VARCHAR(150), 
	accion VARCHAR(50), 
	modulo VARCHAR(50), 
	detalle VARCHAR(255), 
	ip VARCHAR(45), 
	fecha DATETIME, 
	PRIMARY KEY (id), 
	FOREIGN KEY(usuario_id) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `citas`;
CREATE TABLE citas (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	paciente_id INTEGER NOT NULL, 
	medico_id INTEGER NOT NULL, 
	especialidad VARCHAR(80), 
	fecha DATE NOT NULL, 
	hora_inicio TIME NOT NULL, 
	hora_fin TIME, 
	estado VARCHAR(20), 
	motivo VARCHAR(200), 
	motivo_cambio VARCHAR(200), 
	motivo_cancelacion VARCHAR(200), 
	created_by INTEGER, 
	created_at DATETIME, 
	updated_at DATETIME, 
	PRIMARY KEY (id), 
	FOREIGN KEY(paciente_id) REFERENCES pacientes (id), 
	FOREIGN KEY(medico_id) REFERENCES usuarios (id), 
	FOREIGN KEY(created_by) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `comprobantes`;
CREATE TABLE comprobantes (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	paciente_id INTEGER NOT NULL, 
	tipo VARCHAR(15) NOT NULL, 
	serie VARCHAR(10), 
	correlativo INTEGER, 
	numero VARCHAR(20), 
	metodo_pago VARCHAR(20), 
	subtotal NUMERIC(10, 2), 
	igv NUMERIC(10, 2), 
	total NUMERIC(10, 2), 
	estado VARCHAR(20), 
	saldo_pendiente NUMERIC(10, 2), 
	sunat_estado VARCHAR(20), 
	sunat_hash VARCHAR(64), 
	fecha DATETIME, 
	created_by INTEGER, 
	PRIMARY KEY (id), 
	FOREIGN KEY(paciente_id) REFERENCES pacientes (id), 
	FOREIGN KEY(created_by) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `emergencias`;
CREATE TABLE emergencias (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	paciente_id INTEGER, 
	dni VARCHAR(15), 
	nombres VARCHAR(150) NOT NULL, 
	motivo_ingreso TEXT, 
	nivel_triage INTEGER, 
	cama_id INTEGER, 
	medico_id INTEGER, 
	estado VARCHAR(25), 
	fecha_ingreso DATETIME, 
	created_by INTEGER, 
	PRIMARY KEY (id), 
	FOREIGN KEY(paciente_id) REFERENCES pacientes (id), 
	FOREIGN KEY(cama_id) REFERENCES camas (id), 
	FOREIGN KEY(medico_id) REFERENCES usuarios (id), 
	FOREIGN KEY(created_by) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `notificaciones`;
CREATE TABLE notificaciones (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	usuario_id INTEGER NOT NULL, 
	titulo VARCHAR(120) NOT NULL, 
	mensaje VARCHAR(255), 
	tipo VARCHAR(30), 
	url VARCHAR(200), 
	leida BOOL, 
	created_at DATETIME, 
	PRIMARY KEY (id), 
	FOREIGN KEY(usuario_id) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `comprobante_items`;
CREATE TABLE comprobante_items (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	comprobante_id INTEGER NOT NULL, 
	descripcion VARCHAR(200) NOT NULL, 
	tipo_servicio VARCHAR(30), 
	cantidad INTEGER, 
	precio_unitario NUMERIC(10, 2), 
	importe NUMERIC(10, 2), 
	PRIMARY KEY (id), 
	FOREIGN KEY(comprobante_id) REFERENCES comprobantes (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `consultas`;
CREATE TABLE consultas (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	paciente_id INTEGER NOT NULL, 
	medico_id INTEGER NOT NULL, 
	cita_id INTEGER, 
	motivo TEXT NOT NULL, 
	codigo_cie10 VARCHAR(10), 
	diagnostico VARCHAR(250), 
	tratamiento TEXT, 
	observaciones TEXT, 
	facturado BOOL, 
	comprobante_id INTEGER, 
	fecha DATETIME, 
	PRIMARY KEY (id), 
	FOREIGN KEY(paciente_id) REFERENCES pacientes (id), 
	FOREIGN KEY(medico_id) REFERENCES usuarios (id), 
	FOREIGN KEY(cita_id) REFERENCES citas (id), 
	FOREIGN KEY(comprobante_id) REFERENCES comprobantes (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `hospitalizaciones`;
CREATE TABLE hospitalizaciones (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	emergencia_id INTEGER, 
	paciente_id INTEGER, 
	cama_id INTEGER, 
	medico_id INTEGER, 
	estado VARCHAR(20), 
	fecha_orden DATETIME, 
	PRIMARY KEY (id), 
	FOREIGN KEY(emergencia_id) REFERENCES emergencias (id), 
	FOREIGN KEY(paciente_id) REFERENCES pacientes (id), 
	FOREIGN KEY(cama_id) REFERENCES camas (id), 
	FOREIGN KEY(medico_id) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `documentos_clinicos`;
CREATE TABLE documentos_clinicos (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	paciente_id INTEGER NOT NULL, 
	consulta_id INTEGER, 
	medico_id INTEGER, 
	nombre_archivo VARCHAR(255) NOT NULL, 
	archivo VARCHAR(255) NOT NULL, 
	tipo VARCHAR(50), 
	descripcion VARCHAR(250), 
	tamano INTEGER, 
	created_at DATETIME, 
	PRIMARY KEY (id), 
	FOREIGN KEY(paciente_id) REFERENCES pacientes (id), 
	FOREIGN KEY(consulta_id) REFERENCES consultas (id), 
	FOREIGN KEY(medico_id) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `ordenes_laboratorio`;
CREATE TABLE ordenes_laboratorio (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	paciente_id INTEGER NOT NULL, 
	medico_id INTEGER NOT NULL, 
	consulta_id INTEGER, 
	indicaciones TEXT, 
	estado VARCHAR(20), 
	facturado BOOL, 
	comprobante_id INTEGER, 
	fecha_orden DATETIME, 
	fecha_resultado DATETIME, 
	registrado_por INTEGER, 
	PRIMARY KEY (id), 
	FOREIGN KEY(paciente_id) REFERENCES pacientes (id), 
	FOREIGN KEY(medico_id) REFERENCES usuarios (id), 
	FOREIGN KEY(consulta_id) REFERENCES consultas (id), 
	FOREIGN KEY(comprobante_id) REFERENCES comprobantes (id), 
	FOREIGN KEY(registrado_por) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `recetas`;
CREATE TABLE recetas (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	paciente_id INTEGER NOT NULL, 
	medico_id INTEGER NOT NULL, 
	consulta_id INTEGER, 
	estado VARCHAR(20), 
	fecha DATETIME, 
	PRIMARY KEY (id), 
	FOREIGN KEY(paciente_id) REFERENCES pacientes (id), 
	FOREIGN KEY(medico_id) REFERENCES usuarios (id), 
	FOREIGN KEY(consulta_id) REFERENCES consultas (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `examenes`;
CREATE TABLE examenes (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	orden_id INTEGER NOT NULL, 
	nombre VARCHAR(120) NOT NULL, 
	resultado VARCHAR(120), 
	unidad VARCHAR(40), 
	valor_referencia VARCHAR(80), 
	observacion VARCHAR(200), 
	PRIMARY KEY (id), 
	FOREIGN KEY(orden_id) REFERENCES ordenes_laboratorio (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `movimientos_inventario`;
CREATE TABLE movimientos_inventario (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	medicamento_id INTEGER NOT NULL, 
	tipo VARCHAR(15) NOT NULL, 
	cantidad INTEGER NOT NULL, 
	motivo VARCHAR(150), 
	receta_id INTEGER, 
	usuario_id INTEGER, 
	fecha DATETIME, 
	PRIMARY KEY (id), 
	FOREIGN KEY(medicamento_id) REFERENCES medicamentos (id), 
	FOREIGN KEY(receta_id) REFERENCES recetas (id), 
	FOREIGN KEY(usuario_id) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `receta_items`;
CREATE TABLE receta_items (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	receta_id INTEGER NOT NULL, 
	medicamento_id INTEGER, 
	descripcion VARCHAR(150) NOT NULL, 
	dosis VARCHAR(120), 
	cantidad INTEGER, 
	dispensado BOOL, 
	facturado BOOL, 
	comprobante_id INTEGER, 
	PRIMARY KEY (id), 
	FOREIGN KEY(receta_id) REFERENCES recetas (id), 
	FOREIGN KEY(medicamento_id) REFERENCES medicamentos (id), 
	FOREIGN KEY(comprobante_id) REFERENCES comprobantes (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================
--  DATOS INICIALES
-- ============================================================

-- Usuario administrador (único usuario precargado).
--   Acceso:  admin@neoclinic.pe   /   Admin1234!
INSERT INTO usuarios (nombre_completo, username, email, password_hash, rol, estado, created_at, updated_at)
VALUES ('Administrador del Sistema', 'admin', 'admin@neoclinic.pe',
        'scrypt:32768:8:1$skuOamOxcYJfJKVG$2a7955210e8bd24a1f59d1278d23385019fe4b72578804e10398d925d166679c9ac2922b15a633a8e9941b8f12e2d52cbe0a21027b0b15c694f7c5bae954e3aa',
        'administrador', 'activo', NOW(), NOW());

-- Catálogo CIE-10 (diagnósticos frecuentes) — configuración del sistema.
INSERT INTO cie10 (codigo, descripcion) VALUES
  ('J00', 'Rinofaringitis aguda (resfriado común)'),
  ('J02.9', 'Faringitis aguda'),
  ('J03.9', 'Amigdalitis aguda'),
  ('J01.9', 'Sinusitis aguda'),
  ('J20.9', 'Bronquitis aguda'),
  ('J18.9', 'Neumonía, no especificada'),
  ('J45.9', 'Asma, no especificada'),
  ('J44.9', 'Enfermedad pulmonar obstructiva crónica'),
  ('J11', 'Influenza'),
  ('U07.1', 'COVID-19'),
  ('A09', 'Diarrea y gastroenteritis de presunto origen infeccioso'),
  ('A15.0', 'Tuberculosis pulmonar'),
  ('B82.9', 'Parasitosis intestinal'),
  ('B86', 'Escabiosis'),
  ('K29.7', 'Gastritis, no especificada'),
  ('K30', 'Dispepsia funcional'),
  ('K35.8', 'Apendicitis aguda'),
  ('K02.9', 'Caries dental'),
  ('I10', 'Hipertensión esencial (primaria)'),
  ('I20.9', 'Angina de pecho'),
  ('E11.9', 'Diabetes mellitus tipo 2'),
  ('E66.9', 'Obesidad'),
  ('E03.9', 'Hipotiroidismo'),
  ('E78.5', 'Hiperlipidemia, no especificada'),
  ('N39.0', 'Infección de vías urinarias, sitio no especificado'),
  ('N18.9', 'Enfermedad renal crónica'),
  ('D50.9', 'Anemia por deficiencia de hierro'),
  ('M54.5', 'Lumbago'),
  ('M25.5', 'Dolor articular'),
  ('L20', 'Dermatitis atópica'),
  ('H10.9', 'Conjuntivitis'),
  ('R51', 'Cefalea'),
  ('R50.9', 'Fiebre, no especificada'),
  ('R10.4', 'Dolor abdominal'),
  ('F41.9', 'Trastorno de ansiedad'),
  ('F32.9', 'Episodio depresivo'),
  ('Z00.0', 'Examen médico general'),
  ('Z34', 'Supervisión de embarazo normal'),
  ('O80', 'Parto único espontáneo'),
  ('T14.9', 'Traumatismo de región no especificada');

-- Catálogo de servicios y tarifas (S/) — configuración del sistema.
INSERT INTO servicios (nombre, tipo, tarifa) VALUES
  ('Consulta Médica General', 'consulta', 50.00),
  ('Consulta Especializada', 'consulta', 80.00),
  ('Examen de Laboratorio', 'examen', 40.00),
  ('Curación / Tópico', 'procedimiento', 30.00),
  ('Inyectable', 'procedimiento', 15.00),
  ('Electrocardiograma', 'procedimiento', 60.00);

-- Camas (inventario físico) — configuración del sistema.
INSERT INTO camas (codigo, area, estado) VALUES
  ('E-01', 'emergencia', 'disponible'),
  ('E-02', 'emergencia', 'disponible'),
  ('E-03', 'emergencia', 'disponible'),
  ('E-04', 'emergencia', 'disponible'),
  ('E-05', 'emergencia', 'disponible'),
  ('E-06', 'emergencia', 'disponible'),
  ('E-07', 'emergencia', 'disponible'),
  ('E-08', 'emergencia', 'disponible'),
  ('E-09', 'emergencia', 'disponible'),
  ('E-10', 'emergencia', 'disponible'),
  ('H-01', 'hospitalizacion', 'disponible'),
  ('H-02', 'hospitalizacion', 'disponible'),
  ('H-03', 'hospitalizacion', 'disponible'),
  ('H-04', 'hospitalizacion', 'disponible'),
  ('H-05', 'hospitalizacion', 'disponible'),
  ('H-06', 'hospitalizacion', 'disponible'),
  ('H-07', 'hospitalizacion', 'disponible'),
  ('H-08', 'hospitalizacion', 'disponible'),
  ('H-09', 'hospitalizacion', 'disponible'),
  ('H-10', 'hospitalizacion', 'disponible');

-- Fin del script.