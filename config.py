"""Configuración central de NeoClinic v4.0."""
import os
from urllib.parse import quote_plus
from dotenv import load_dotenv

basedir = os.path.abspath(os.path.dirname(__file__))
load_dotenv(os.path.join(basedir, ".env"))


def _database_uri():
    """
    Selección de base de datos por prioridad:
      1) DATABASE_URL explícita en el .env (escape hatch para cualquier motor).
      2) MySQL 8.0 (motor oficial del ERS) en cuanto se define DB_PASSWORD.
      3) SQLite local (modo desarrollo, no requiere servidor) si no hay credenciales.
    Para pasar a MySQL basta con llenar DB_PASSWORD (y los demás DB_* si difieren).
    """
    if os.getenv("DATABASE_URL"):
        return os.getenv("DATABASE_URL")

    password = os.getenv("DB_PASSWORD", "")
    if password:
        user = quote_plus(os.getenv("DB_USER", "root"))
        host = os.getenv("DB_HOST", "localhost")
        port = os.getenv("DB_PORT", "3306")
        name = os.getenv("DB_NAME", "neoclinic")
        return (f"mysql+pymysql://{user}:{quote_plus(password)}@{host}:{port}/{name}"
                "?charset=utf8mb4")

    return f"sqlite:///{os.path.join(basedir, 'neoclinic.db')}"


class Config:
    SECRET_KEY = os.getenv("SECRET_KEY", "dev-neoclinic-secret-change-me")
    WTF_CSRF_TIME_LIMIT = None          # el token vale mientras dure la sesión

    SQLALCHEMY_DATABASE_URI = _database_uri()
    SQLALCHEMY_TRACK_MODIFICATIONS = False
    SQLALCHEMY_ENGINE_OPTIONS = {
        "pool_pre_ping": True,
        "pool_recycle": 280,
    }

    UPLOAD_FOLDER = os.path.join(basedir, "app", "static", "uploads")
    MAX_CONTENT_LENGTH = 16 * 1024 * 1024
    ALLOWED_EXTENSIONS = {"pdf", "png", "jpg", "jpeg", "gif", "webp", "doc", "docx", "xls", "xlsx"}

    RENIEC_API_URL = os.getenv("RENIEC_API_URL", "https://graphperu.daustinn.com/api/query")
    RENIEC_TIMEOUT = int(os.getenv("RENIEC_TIMEOUT", "8"))

    IGV_PORCENTAJE = float(os.getenv("IGV_PORCENTAJE", "18"))
    COMPROBANTE_SERIE_FACTURA = os.getenv("COMPROBANTE_SERIE_FACTURA", "F001")
    COMPROBANTE_SERIE_BOLETA = os.getenv("COMPROBANTE_SERIE_BOLETA", "B001")
    TARIFA_CONSULTA = float(os.getenv("TARIFA_CONSULTA", "50.00"))
    TARIFA_EXAMEN_LAB = float(os.getenv("TARIFA_EXAMEN_LAB", "40.00"))

    SUNAT_SIMULAR = os.getenv("SUNAT_SIMULAR", "1") == "1"
    TWILIO_SIMULAR = os.getenv("TWILIO_SIMULAR", "1") == "1"
    EMAIL_SIMULAR = os.getenv("EMAIL_SIMULAR", "1") == "1"
    TWILIO_ACCOUNT_SID = os.getenv("TWILIO_ACCOUNT_SID", "")
    TWILIO_AUTH_TOKEN = os.getenv("TWILIO_AUTH_TOKEN", "")
    TWILIO_FROM = os.getenv("TWILIO_FROM", "")
    SMTP_HOST = os.getenv("SMTP_HOST", "")
    SMTP_PORT = int(os.getenv("SMTP_PORT", "587"))
    SMTP_USER = os.getenv("SMTP_USER", "")
    SMTP_PASSWORD = os.getenv("SMTP_PASSWORD", "")
    SMTP_FROM = os.getenv("SMTP_FROM", "NeoClinic <no-reply@neoclinic.pe>")
