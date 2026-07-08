"""
Punto de entrada de NeoClinic v4.0.
Ejecuta el servidor con soporte WebSocket (Flask-SocketIO).

    python run.py
"""
import os
from app import create_app
from app.extensions import socketio

app = create_app()

if __name__ == "__main__":
    debug = os.getenv("FLASK_DEBUG", "1") == "1"
    print("=" * 56)
    print("  NeoClinic v4.0  ·  http://localhost:5000")
    print("  Usuario admin:  admin@neoclinic.pe  /  Admin1234!")
    print("=" * 56)
    socketio.run(app, host="0.0.0.0", port=5000, debug=debug,
                 allow_unsafe_werkzeug=True)
