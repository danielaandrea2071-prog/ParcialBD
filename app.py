"""
DELGADO & DELGADO - FIRMA DE ABOGADOS
API REST con Flask - Parcial 2
"""

import sqlite3
import hashlib
import os
from flask import Flask, request, jsonify, g
from functools import wraps

app = Flask(__name__)

# ── Configuración ──────────────────────────────────────────────
BASE_DIR  = os.path.dirname(os.path.abspath(__file__))
DB_PATH   = os.path.join(BASE_DIR, 'db', 'delgado.db')
SCHEMA    = os.path.join(BASE_DIR, 'db', 'schema.sql')

# ── Helpers de Base de Datos ───────────────────────────────────
def get_db():
    if 'db' not in g:
        g.db = sqlite3.connect(DB_PATH)
        g.db.row_factory = sqlite3.Row
        g.db.execute("PRAGMA foreign_keys = ON")
    return g.db

@app.teardown_appcontext
def close_db(error):
    db = g.pop('db', None)
    if db is not None:
        db.close()

def init_db():
    # Crear la carpeta db/ si no existe
    os.makedirs(os.path.dirname(DB_PATH), exist_ok=True)
    db = sqlite3.connect(DB_PATH)
    db.row_factory = sqlite3.Row
    db.execute("PRAGMA foreign_keys = ON")
    with open(SCHEMA, 'r', encoding='utf-8') as f:
        db.executescript(f.read())
    db.close()

def query_db(query, args=(), one=False):
    cur = get_db().execute(query, args)
    rv = cur.fetchall()
    return (rv[0] if rv else None) if one else rv

def rows_to_list(rows):
    return [dict(r) for r in rows]

# ── Respuestas estándar ────────────────────────────────────────
def ok(data=None, msg="OK", code=200):
    return jsonify({"status": "success", "message": msg, "data": data}), code

def err(msg="Error", code=400):
    return jsonify({"status": "error", "message": msg}), code

# ══════════════════════════════════════════════════════════════
# MÓDULO: USUARIOS / ABOGADOS
# ══════════════════════════════════════════════════════════════

@app.route('/api/usuarios', methods=['GET'])
def get_usuarios():
    """Consultar todos los usuarios/abogados."""
    rows = query_db(
        "SELECT id_usuario, nombre, apellido, email, rol, activo FROM usuarios"
    )
    return ok(rows_to_list(rows))

@app.route('/api/usuarios/<int:id_usuario>', methods=['GET'])
def get_usuario(id_usuario):
    """Consultar un usuario por ID."""
    row = query_db(
        "SELECT id_usuario, nombre, apellido, email, rol, activo FROM usuarios WHERE id_usuario=?",
        (id_usuario,), one=True
    )
    if not row:
        return err("Usuario no encontrado", 404)
    return ok(dict(row))

@app.route('/api/usuarios', methods=['POST'])
def create_usuario():
    """Crear un nuevo usuario/abogado."""
    data = request.get_json()
    required = ['nombre', 'apellido', 'email', 'password']
    if not all(k in data for k in required):
        return err(f"Campos requeridos: {required}")

    pw_hash = hashlib.sha256(data['password'].encode()).hexdigest()
    try:
        db = get_db()
        cur = db.execute(
            "INSERT INTO usuarios (nombre, apellido, email, password_hash, rol) VALUES (?,?,?,?,?)",
            (data['nombre'], data['apellido'], data['email'], pw_hash,
             data.get('rol', 'abogado'))
        )
        db.commit()
        return ok({"id_usuario": cur.lastrowid}, "Usuario creado", 201)
    except sqlite3.IntegrityError as e:
        return err(f"Email ya registrado: {e}")

# ══════════════════════════════════════════════════════════════
# MÓDULO: ASEGURADORAS
# ══════════════════════════════════════════════════════════════

@app.route('/api/aseguradoras', methods=['GET'])
def get_aseguradoras():
    """Consultar todas las aseguradoras."""
    rows = query_db("SELECT * FROM aseguradoras WHERE activo=1")
    return ok(rows_to_list(rows))

@app.route('/api/aseguradoras/<int:id_aseguradora>', methods=['GET'])
def get_aseguradora(id_aseguradora):
    row = query_db("SELECT * FROM aseguradoras WHERE id_aseguradora=?", (id_aseguradora,), one=True)
    if not row:
        return err("Aseguradora no encontrada", 404)
    return ok(dict(row))

@app.route('/api/aseguradoras', methods=['POST'])
def create_aseguradora():
    """Crear una nueva aseguradora."""
    data = request.get_json()
    if 'nombre' not in data:
        return err("El campo 'nombre' es requerido")
    try:
        db = get_db()
        cur = db.execute(
            "INSERT INTO aseguradoras (nombre, descripcion) VALUES (?,?)",
            (data['nombre'], data.get('descripcion', ''))
        )
        db.commit()
        return ok({"id_aseguradora": cur.lastrowid}, "Aseguradora creada", 201)
    except sqlite3.IntegrityError:
        return err("Aseguradora ya existe")

# ══════════════════════════════════════════════════════════════
# MÓDULO: JUZGADOS
# ══════════════════════════════════════════════════════════════

@app.route('/api/juzgados', methods=['GET'])
def get_juzgados():
    """Consultar todos los juzgados."""
    rows = query_db("SELECT * FROM juzgados WHERE activo=1")
    return ok(rows_to_list(rows))

@app.route('/api/juzgados', methods=['POST'])
def create_juzgado():
    """Crear un nuevo juzgado."""
    data = request.get_json()
    if 'nombre' not in data:
        return err("El campo 'nombre' es requerido")
    try:
        db = get_db()
        cur = db.execute(
            "INSERT INTO juzgados (nombre, ubicacion) VALUES (?,?)",
            (data['nombre'], data.get('ubicacion', ''))
        )
        db.commit()
        return ok({"id_juzgado": cur.lastrowid}, "Juzgado creado", 201)
    except sqlite3.IntegrityError:
        return err("Juzgado ya existe")

# ══════════════════════════════════════════════════════════════
# MÓDULO: TIPOS DE CASO
# ══════════════════════════════════════════════════════════════

@app.route('/api/tipos_caso', methods=['GET'])
def get_tipos_caso():
    """Consultar todos los tipos de caso."""
    rows = query_db("SELECT * FROM tipos_caso")
    return ok(rows_to_list(rows))

@app.route('/api/tipos_caso', methods=['POST'])
def create_tipo_caso():
    """Crear un nuevo tipo de caso."""
    data = request.get_json()
    if 'nombre' not in data:
        return err("El campo 'nombre' es requerido")
    try:
        db = get_db()
        cur = db.execute(
            "INSERT INTO tipos_caso (nombre, descripcion) VALUES (?,?)",
            (data['nombre'], data.get('descripcion', ''))
        )
        db.commit()
        return ok({"id_tipo_caso": cur.lastrowid}, "Tipo de caso creado", 201)
    except sqlite3.IntegrityError:
        return err("Tipo de caso ya existe")

# ══════════════════════════════════════════════════════════════
# MÓDULO: EXPEDIENTES  ← núcleo del sistema
# ══════════════════════════════════════════════════════════════

@app.route('/api/expedientes', methods=['GET'])
def get_expedientes():
    """
    Consultar todos los expedientes (vista detallada).
    Query params opcionales: estado, id_abogado, id_aseguradora
    """
    estado        = request.args.get('estado')
    id_abogado    = request.args.get('id_abogado')
    id_aseguradora = request.args.get('id_aseguradora')

    query  = "SELECT * FROM v_expedientes_detalle WHERE 1=1"
    params = []
    if estado:
        query += " AND estado=?"; params.append(estado)
    if id_abogado:
        query += " AND id_expediente IN (SELECT id_expediente FROM expedientes WHERE id_abogado=?)"; params.append(id_abogado)
    if id_aseguradora:
        query += " AND aseguradora=(SELECT nombre FROM aseguradoras WHERE id_aseguradora=?)"; params.append(id_aseguradora)

    rows = query_db(query, params)
    return ok(rows_to_list(rows))

@app.route('/api/expedientes/<int:id_expediente>', methods=['GET'])
def get_expediente(id_expediente):
    """Consultar un expediente por ID."""
    row = query_db(
        "SELECT * FROM v_expedientes_detalle WHERE id_expediente=?",
        (id_expediente,), one=True
    )
    if not row:
        return err("Expediente no encontrado", 404)
    return ok(dict(row))

@app.route('/api/expedientes', methods=['POST'])
def create_expediente():
    """
    Crear un nuevo expediente.
    Body JSON requerido:
      codigo_expediente, conductor, fecha_inicio,
      id_aseguradora, id_tipo_caso, id_abogado
    """
    data = request.get_json()
    required = ['codigo_expediente', 'conductor', 'fecha_inicio',
                'id_aseguradora', 'id_tipo_caso', 'id_abogado']
    if not all(k in data for k in required):
        return err(f"Campos requeridos: {required}")

    try:
        db = get_db()
        cur = db.execute("""
            INSERT INTO expedientes
              (codigo_expediente, conductor, numero_caso, fecha_inicio,
               fecha_finalizacion, formato, estado,
               id_aseguradora, id_juzgado, id_tipo_caso, id_abogado)
            VALUES (?,?,?,?,?,?,?,?,?,?,?)
        """, (
            data['codigo_expediente'],
            data['conductor'],
            data.get('numero_caso'),
            data['fecha_inicio'],
            data.get('fecha_finalizacion'),
            data.get('formato'),
            data.get('estado', 'pendiente'),
            data['id_aseguradora'],
            data.get('id_juzgado'),
            data['id_tipo_caso'],
            data['id_abogado']
        ))
        db.commit()
        return ok({"id_expediente": cur.lastrowid}, "Expediente creado", 201)
    except sqlite3.IntegrityError as e:
        return err(f"Error de integridad: {e}")

@app.route('/api/expedientes/<int:id_expediente>', methods=['PUT'])
def update_expediente(id_expediente):
    """Actualizar estado u otros campos de un expediente."""
    data = request.get_json()
    campos = []
    valores = []
    permitidos = ['conductor', 'estado', 'id_juzgado', 'fecha_finalizacion',
                  'numero_caso', 'formato', 'id_abogado']
    for campo in permitidos:
        if campo in data:
            campos.append(f"{campo}=?")
            valores.append(data[campo])
    if not campos:
        return err("No hay campos válidos para actualizar")
    valores.append(id_expediente)
    db = get_db()
    db.execute(f"UPDATE expedientes SET {','.join(campos)}, updated_at=datetime('now') WHERE id_expediente=?", valores)
    db.commit()
    return ok(msg="Expediente actualizado")

# ══════════════════════════════════════════════════════════════
# VISTAS / REPORTES
# ══════════════════════════════════════════════════════════════

@app.route('/api/dashboard', methods=['GET'])
def dashboard():
    """Resumen para el panel principal (cuenta por estado)."""
    rows = query_db("SELECT * FROM v_resumen_estados")
    return ok(rows_to_list(rows))

@app.route('/api/reportes/abogados', methods=['GET'])
def reporte_abogados():
    """Expedientes por abogado."""
    rows = query_db("SELECT * FROM v_expedientes_por_abogado")
    return ok(rows_to_list(rows))

@app.route('/api/reportes/aseguradoras', methods=['GET'])
def reporte_aseguradoras():
    """Expedientes por aseguradora."""
    rows = query_db("SELECT * FROM v_expedientes_por_aseguradora")
    return ok(rows_to_list(rows))

@app.route('/api/agenda/hoy', methods=['GET'])
def agenda_hoy():
    """Agenda del día."""
    rows = query_db("SELECT * FROM v_agenda_hoy")
    return ok(rows_to_list(rows))

# ══════════════════════════════════════════════════════════════
# AUTH (Login básico)
# ══════════════════════════════════════════════════════════════

@app.route('/api/login', methods=['POST'])
def login():
    """Autenticación básica de usuario."""
    data = request.get_json()
    if not data or 'email' not in data or 'password' not in data:
        return err("Email y password requeridos")
    pw_hash = hashlib.sha256(data['password'].encode()).hexdigest()
    row = query_db(
        "SELECT id_usuario, nombre, apellido, rol FROM usuarios WHERE email=? AND password_hash=? AND activo=1",
        (data['email'], pw_hash), one=True
    )
    if not row:
        return err("Credenciales inválidas", 401)
    return ok(dict(row), "Login exitoso")

# ── Inicialización ─────────────────────────────────────────────
if __name__ == '__main__':
    init_db()
    print("✅ Base de datos inicializada")
    print("🚀 Servidor corriendo en http://localhost:5000")
    app.run(debug=True, host='0.0.0.0', port=5000)
