from flask import Flask, render_template, request, jsonify, send_file, session, redirect, url_for, flash
from sklearn.metrics import accuracy_score
from werkzeug.security import generate_password_hash, check_password_hash
from functools import wraps
import os
import face_recognition
import cv2
import numpy as np
import pickle
import csv
import pandas as pd
from datetime import datetime, timedelta
import base64
from io import BytesIO
from PIL import Image
import time
import logging
import json
import secrets

app = Flask(__name__)
app.config['MAX_CONTENT_LENGTH'] = 16 * 1024 * 1024  # 16MB max file size
app.config['SECRET_KEY'] = secrets.token_hex(16)

# Setup logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Configuration
ENCODINGS_DIR = 'encodings'
ATTENDANCE_DIR = 'attendance'
USERS_DIR = 'users'
ATTENDANCE_FILE = os.path.join(ATTENDANCE_DIR, 'attendance.csv')
USERS_FILE = os.path.join(USERS_DIR, 'users.json')
CONFIG_FILE = 'config.json'

# Create directories
for directory in [ENCODINGS_DIR, ATTENDANCE_DIR, USERS_DIR]:
    os.makedirs(directory, exist_ok=True)

# Default configuration
DEFAULT_CONFIG = {
    'tolerance': 0.45,
    'max_faces_per_person': 5,
    'attendance_cooldown_minutes': 30,
    'image_quality_threshold': 0.6,
    'session_timeout_hours': 8
}

def load_config():
    """Load configuration from file or create default"""
    try:
        if os.path.exists(CONFIG_FILE):
            with open(CONFIG_FILE, 'r') as f:
                config = json.load(f)
                return {**DEFAULT_CONFIG, **config}
    except Exception as e:
        logger.error(f"Error loading config: {e}")
    return DEFAULT_CONFIG

def save_config(config):
    """Save configuration to file"""
    try:
        with open(CONFIG_FILE, 'w') as f:
            json.dump(config, f, indent=2)
    except Exception as e:
        logger.error(f"Error saving config: {e}")

def load_users():
    """Load users from file or create default admin"""
    try:
        if os.path.exists(USERS_FILE):
            with open(USERS_FILE, 'r') as f:
                return json.load(f)
        else:
            # Create default admin user
            default_admin = {
                'password': generate_password_hash('admin123'),
                'role': 'admin',
                'nim': 'ADMIN001',
                'nama_lengkap': 'Administrator',
                'email': 'admin@system.com',
                'created_at': datetime.now().isoformat(),
                'is_active': True,
                'has_registered_face': False
            }
            users = {'admin': default_admin}
            save_users(users)
            return users
    except Exception as e:
        logger.error(f"Error loading users: {e}")
        return {}

def save_users(users):
    """Save users to file"""
    try:
        with open(USERS_FILE, 'w') as f:
            json.dump(users, f, indent=2)
    except Exception as e:
        logger.error(f"Error saving users: {e}")

def login_required(f):
    """Decorator to require login"""
    @wraps(f)
    def decorated_function(*args, **kwargs):
        if 'user_id' not in session:
            flash('Silakan login terlebih dahulu', 'error')
            return redirect(url_for('login'))
        
        # Check session timeout
        config = load_config()
        timeout_hours = config.get('session_timeout_hours', 8)
        
        if 'login_time' in session:
            login_time = datetime.fromisoformat(session['login_time'])
            if datetime.now() - login_time > timedelta(hours=timeout_hours):
                session.clear()
                flash('Sesi telah berakhir. Silakan login kembali', 'error')
                return redirect(url_for('login'))
        
        return f(*args, **kwargs)
    return decorated_function

def admin_required(f):
    """Decorator to require admin role"""
    @wraps(f)
    def decorated_function(*args, **kwargs):
        if 'user_id' not in session:
            flash('Silakan login terlebih dahulu', 'error')
            return redirect(url_for('login'))
        
        if session.get('user_role') != 'admin':
            flash('Akses ditolak. Hanya admin yang dapat mengakses halaman ini', 'error')
            return redirect(url_for('dashboard'))
        
        return f(*args, **kwargs)
    return decorated_function

def load_known_faces():
    """Load known faces from encodings directory"""
    known_encodings = []
    known_names = []
    face_count = {}
    
    try:
        for filename in os.listdir(ENCODINGS_DIR):
            if filename.endswith('.pkl'):
                name = os.path.splitext(filename)[0]
                filepath = os.path.join(ENCODINGS_DIR, filename)
                
                with open(filepath, 'rb') as f:
                    encodings = pickle.load(f)
                    if isinstance(encodings, list):
                        face_count[name] = len(encodings)
                        for encoding in encodings:
                            known_encodings.append(encoding)
                            known_names.append(name)
                    else:
                        face_count[name] = 1
                        known_encodings.append(encodings)
                        known_names.append(name)
                        
        logger.info(f"Loaded {len(known_encodings)} face encodings for {len(face_count)} people")
        return known_encodings, known_names, face_count
        
    except Exception as e:
        logger.error(f"Error loading known faces: {e}")
        return [], [], {}

def mark_attendance(name):
    """Mark attendance with better error handling and debugging"""
    now = datetime.now()
    date_str = now.strftime('%Y-%m-%d')
    time_str = now.strftime('%H:%M:%S')
    
    # Ensure attendance directory exists
    os.makedirs(ATTENDANCE_DIR, exist_ok=True)
    
    # Create CSV with headers if it doesn't exist
    if not os.path.exists(ATTENDANCE_FILE):
        try:
            with open(ATTENDANCE_FILE, mode='w', newline='', encoding='utf-8') as f:
                writer = csv.writer(f)
                writer.writerow(['Nama', 'Tanggal', 'Waktu'])
            logger.info(f"Created new attendance file: {ATTENDANCE_FILE}")
        except Exception as e:
            logger.error(f"Error creating attendance file: {e}")
            return False
    
    try:
        # Check if file is writable
        if not os.access(ATTENDANCE_FILE, os.W_OK):
            logger.error(f"Attendance file is not writable: {ATTENDANCE_FILE}")
            return False
            
        with open(ATTENDANCE_FILE, mode='a', newline='', encoding='utf-8') as f:
            writer = csv.writer(f)
            writer.writerow([name, date_str, time_str])
            f.flush()  # Force write to disk
            os.fsync(f.fileno())  # Force OS to write to disk
        
        logger.info(f"Attendance marked for {name} at {date_str} {time_str}")
        
        # Verify the data was written
        if verify_attendance_written(name, date_str, time_str):
            logger.info(f"Attendance verification successful for {name}")
            return True
        else:
            logger.error(f"Attendance verification failed for {name}")
            return False
        
    except Exception as e:
        logger.error(f"Error marking attendance: {e}")
        return False

def verify_attendance_written(name, date_str, time_str):
    """Verify that attendance was actually written to the file"""
    try:
        if not os.path.exists(ATTENDANCE_FILE):
            return False
            
        with open(ATTENDANCE_FILE, 'r', newline='', encoding='utf-8') as f:
            reader = csv.reader(f)
            rows = list(reader)
            
        # Check if the last row matches what we just wrote
        if len(rows) > 1:  # More than just header
            last_row = rows[-1]
            if len(last_row) >= 3:
                return (last_row[0] == name and 
                       last_row[1] == date_str and 
                       last_row[2] == time_str)
        
        return False
        
    except Exception as e:
        logger.error(f"Error verifying attendance: {e}")
        return False

def check_attendance_cooldown(name, cooldown_minutes=30):
    """Check if person is still in cooldown period with better error handling"""
    if not os.path.exists(ATTENDANCE_FILE):
        return False
        
    try:
        with open(ATTENDANCE_FILE, 'r', newline='', encoding='utf-8') as f:
            reader = csv.reader(f)
            rows = list(reader)
            
        if len(rows) <= 1:  # Only header or empty
            return False
            
        # Get last attendance for this person
        for row in reversed(rows[1:]):  # Skip header
            if len(row) >= 3 and row[0] == name:
                try:
                    last_datetime = datetime.strptime(f"{row[1]} {row[2]}", '%Y-%m-%d %H:%M:%S')
                    time_diff = datetime.now() - last_datetime
                    is_in_cooldown = time_diff.total_seconds() < (cooldown_minutes * 60)
                    
                    if is_in_cooldown:
                        logger.info(f"User {name} is in cooldown. Last attendance: {last_datetime}")
                    
                    return is_in_cooldown
                except ValueError as e:
                    logger.error(f"Error parsing datetime for {name}: {e}")
                    continue
        
        return False
        
    except Exception as e:
        logger.error(f"Error checking cooldown: {e}")
        return False
        
# Routes
@app.route('/')
def index():
    """Redirect to login if not authenticated, otherwise to dashboard"""
    if 'user_id' not in session:
        return redirect(url_for('login'))
    return redirect(url_for('dashboard'))

@app.route('/login', methods=['GET', 'POST'])
def login():
    """Login page"""
    if request.method == 'POST':
        username = request.form.get('username', '').strip()
        password = request.form.get('password', '')
        
        if not username or not password:
            flash('Username dan password harus diisi', 'error')
            return render_template('login.html')
        
        users = load_users()
        user = users.get(username)
        
        if user and user.get('is_active') and check_password_hash(user['password'], password):
            session['user_id'] = username
            session['user_role'] = user['role']
            session['user_name'] = user['nama_lengkap']
            session['login_time'] = datetime.now().isoformat()
            
            flash(f'Selamat datang, {user["nama_lengkap"]}!', 'success')
            
            # Redirect based on role
            if user['role'] == 'admin':
                return redirect(url_for('admin_panel'))
            else:
                return redirect(url_for('dashboard'))
        else:
            flash('Username atau password salah', 'error')
    
    return render_template('login.html')

@app.route('/register', methods=['GET', 'POST'])
def register():
    """Register new user (student)"""
    if request.method == 'POST':
        username = request.form.get('username', '').strip()
        password = request.form.get('password', '')
        confirm_password = request.form.get('confirm_password', '')
        nim = request.form.get('nim', '').strip()
        nama_lengkap = request.form.get('nama_lengkap', '').strip()
        email = request.form.get('email', '').strip()
        
        # Validation
        if not all([username, password, confirm_password, nim, nama_lengkap, email]):
            flash('Semua field harus diisi', 'error')
            return render_template('register.html')
        
        if password != confirm_password:
            flash('Password dan konfirmasi password tidak sama', 'error')
            return render_template('register.html')
        
        if len(password) < 6:
            flash('Password minimal 6 karakter', 'error')
            return render_template('register.html')
        
        users = load_users()
        
        # Check if username already exists
        if username in users:
            flash('Username sudah digunakan', 'error')
            return render_template('register.html')
        
        # Check if NIM already exists
        for existing_user in users.values():
            if existing_user.get('nim') == nim:
                flash('NIM sudah terdaftar', 'error')
                return render_template('register.html')
        
        # Create new user
        new_user = {
            'password': generate_password_hash(password),
            'role': 'student',
            'nim': nim,
            'nama_lengkap': nama_lengkap,
            'email': email,
            'created_at': datetime.now().isoformat(),
            'is_active': True,
            'has_registered_face': False
        }
        
        users[username] = new_user
        save_users(users)
        
        flash('Pendaftaran berhasil! Silakan login dan daftarkan wajah Anda', 'success')
        return redirect(url_for('login'))
    
    return render_template('register.html')

@app.route('/logout')
def logout():
    """Logout user"""
    session.clear()
    flash('Anda telah logout', 'success')
    return redirect(url_for('login'))

@app.route('/dashboard')
@login_required
def dashboard():
    """Main dashboard"""
    config = load_config()
    known_encodings, known_names, face_count = load_known_faces()
    users = load_users()
    current_user = users.get(session['user_id'])
    
    stats = {
        'total_people': len(face_count),
        'total_faces': len(known_encodings),
        'face_count': face_count,
        'user_role': session.get('user_role'),
        'username': session.get('user_id'),
        'user_name': session.get('user_name'),
        'has_registered_face': current_user.get('has_registered_face', False)
    }
    
    return render_template('dashboard.html', stats=stats, config=config)

@app.route('/absen', methods=['POST'])
@login_required
def absen():
    """Process face recognition and attendance"""
    start_time = time.time()
    config = load_config()
    
    try:
        data_url = request.form.get('image')
        if not data_url:
            return jsonify({'status': 'fail', 'message': 'Tidak ada gambar yang dikirim'})
        
        # Decode image
        img_data = base64.b64decode(data_url.split(',')[1])
        img = Image.open(BytesIO(img_data)).convert('RGB')
        img_np = np.array(img)
        
        # Process face recognition
        rgb_frame = cv2.cvtColor(img_np, cv2.COLOR_RGB2BGR)
        face_locations = face_recognition.face_locations(rgb_frame)
        
        if not face_locations:
            return jsonify({'status': 'fail', 'message': 'Tidak ada wajah terdeteksi'})
        
        face_encodings = face_recognition.face_encodings(rgb_frame, face_locations)
        known_encodings, known_names, face_count = load_known_faces()
        
        if not known_encodings:
            return jsonify({'status': 'fail', 'message': 'Belum ada wajah yang terdaftar'})
        
        for face_encoding in face_encodings:
            matches = face_recognition.compare_faces(known_encodings, face_encoding, tolerance=config.get('tolerance', 0.45))
            face_distances = face_recognition.face_distance(known_encodings, face_encoding)
            
            if len(face_distances) > 0:
                best_match = np.argmin(face_distances)
                if matches[best_match]:
                    name = known_names[best_match]
                    
                    # Check cooldown
                    cooldown_minutes = config.get('attendance_cooldown_minutes', 30)
                    if check_attendance_cooldown(name, cooldown_minutes):
                        return jsonify({
                            'status': 'cooldown',
                            'message': f'{name} sudah absen dalam {cooldown_minutes} menit terakhir'
                        })
                    
                    if mark_attendance(name):
                        end_time = time.time()
                        process_time = end_time - start_time
                        
                        return jsonify({
                            'status': 'success',
                            'name': name,
                            'time': process_time
                        })
        
        return jsonify({'status': 'fail', 'message': 'Wajah tidak dikenali'})
        
    except Exception as e:
        logger.error(f"Error in attendance processing: {e}")
        return jsonify({'status': 'fail', 'message': f'Error: {str(e)}'})

@app.route('/add_face')
@login_required
def add_face():
    """Add face page - only once per user"""
    users = load_users()
    current_user = users.get(session['user_id'])
    
    # Check if user already registered face
    if current_user.get('has_registered_face', False):
        flash('Anda sudah mendaftarkan wajah sebelumnya', 'error')
        return redirect(url_for('dashboard'))
    
    return render_template('add_face.html')

@app.route('/save_face', methods=['POST'])
@login_required
def save_face():
    """Save new face encoding - only once per user"""
    try:
        users = load_users()
        current_user = users.get(session['user_id'])
        
        # Check if user already registered face
        if current_user.get('has_registered_face', False):
            return jsonify({'status': 'fail', 'message': 'Anda sudah mendaftarkan wajah sebelumnya'})
        
        data_url = request.form.get('image')
        if not data_url:
            return jsonify({'status': 'fail', 'message': 'Tidak ada gambar yang dikirim'})
        
        # Use NIM as the name for face recognition
        name = current_user['nim']
        
        # Decode image
        img_data = base64.b64decode(data_url.split(',')[1])
        img = Image.open(BytesIO(img_data)).convert('RGB')
        img_np = np.array(img)
        
        rgb_frame = cv2.cvtColor(img_np, cv2.COLOR_RGB2BGR)
        face_locations = face_recognition.face_locations(rgb_frame)
        
        if not face_locations:
            return jsonify({'status': 'fail', 'message': 'Tidak ada wajah terdeteksi'})
        
        if len(face_locations) > 1:
            return jsonify({'status': 'fail', 'message': 'Terdeteksi lebih dari satu wajah. Pastikan hanya ada satu orang'})
        
        encodings = face_recognition.face_encodings(rgb_frame, face_locations)
        
        if not encodings:
            return jsonify({'status': 'fail', 'message': 'Gagal membuat encoding wajah'})
        
        # Save encoding
        save_path = os.path.join(ENCODINGS_DIR, f'{name}.pkl')
        with open(save_path, 'wb') as f:
            pickle.dump([encodings[0]], f)
        
        # Update user status
        current_user['has_registered_face'] = True
        users[session['user_id']] = current_user
        save_users(users)
        
        return jsonify({
            'status': 'success',
            'message': f'Wajah untuk {current_user["nama_lengkap"]} berhasil didaftarkan'
        })
        
    except Exception as e:
        logger.error(f"Error saving face: {e}")
        return jsonify({'status': 'fail', 'message': f'Error: {str(e)}'})

@app.route('/riwayat')
@login_required
def riwayat():
    """Attendance history page"""
    try:
        data = []
        if os.path.exists(ATTENDANCE_FILE):
            with open(ATTENDANCE_FILE, newline='', encoding='utf-8') as f:
                reader = csv.reader(f)
                next(reader, None)  # Skip header
                data = list(reader)
        
        # If user is not admin, filter to show only their attendance
        if session.get('user_role') != 'admin':
            users = load_users()
            current_user = users.get(session['user_id'])
            if current_user:
                user_nim = current_user['nim']
                data = [row for row in data if row[0] == user_nim]
        
        return render_template('attendance.html', data=data)
    except Exception as e:
        logger.error(f"Error loading attendance history: {e}")
        return render_template('attendance.html', data=[], error=str(e))

@app.route('/admin_panel')
@admin_required
def admin_panel():
    """Admin panel with student management"""
    users = load_users()
    known_encodings, known_names, face_count = load_known_faces()

    # Get student data
    students = []
    for username, user_data in users.items():
        if user_data['role'] == 'student':  # Only include students
            students.append({
                'username': username,
                'nim': user_data['nim'],
                'nama_lengkap': user_data['nama_lengkap'],
                'email': user_data['email'],
                'has_registered_face': user_data.get('has_registered_face', False),
                'created_at': user_data['created_at'],
                'is_active': user_data.get('is_active', True)
            })
    
    # Get attendance statistics
    attendance_stats = {}
    if os.path.exists(ATTENDANCE_FILE):
        try:
            with open(ATTENDANCE_FILE, newline='', encoding='utf-8') as f:
                reader = csv.reader(f)
                next(reader, None)  # Skip header
                for row in reader:
                    nim = row[0]
                    if nim not in attendance_stats:
                        attendance_stats[nim] = 0
                    attendance_stats[nim] += 1
        except Exception as e:
            logger.error(f"Error reading attendance stats: {e}")
    
    stats = {
        'total_students': len(students),
        'registered_faces': len(face_count),
        'total_attendance': sum(attendance_stats.values()),
        'attendance_stats': attendance_stats
    }
    
    return render_template('admin_panel.html', students=students, stats=stats)

@app.route('/delete_student', methods=['POST'])
@admin_required
def delete_student():
    """Delete student data"""
    try:
        username = request.form.get('username', '').strip()
        
        if not username:
            return jsonify({'status': 'fail', 'message': 'Username tidak boleh kosong'})
        
        users = load_users()
        
        if username not in users:
            return jsonify({'status': 'fail', 'message': 'User tidak ditemukan'})
        
        if users[username]['role'] == 'admin':
            return jsonify({'status': 'fail', 'message': 'Tidak dapat menghapus admin'})
        
        user_nim = users[username]['nim']
        
        # Delete face encoding file
        face_file = os.path.join(ENCODINGS_DIR, f'{user_nim}.pkl')
        if os.path.exists(face_file):
            os.remove(face_file)
        
        # Delete user from users.json
        del users[username]
        save_users(users)
        
        return jsonify({
            'status': 'success',
            'message': f'Data mahasiswa {username} berhasil dihapus'
        })
        
    except Exception as e:
        logger.error(f"Error deleting student: {e}")
        return jsonify({'status': 'fail', 'message': f'Error: {str(e)}'})

@app.route('/toggle_student_status', methods=['POST'])
@admin_required
def toggle_student_status():
    """Toggle student active status"""
    try:
        username = request.form.get('username', '').strip()
        
        if not username:
            return jsonify({'status': 'fail', 'message': 'Username tidak boleh kosong'})
        
        users = load_users()
        
        if username not in users:
            return jsonify({'status': 'fail', 'message': 'User tidak ditemukan'})
        
        # Toggle status
        users[username]['is_active'] = not users[username].get('is_active', True)
        save_users(users)
        
        status = 'diaktifkan' if users[username]['is_active'] else 'dinonaktifkan'
        
        return jsonify({
            'status': 'success',
            'message': f'Status mahasiswa {username} berhasil {status}'
        })
        
    except Exception as e:
        logger.error(f"Error toggling student status: {e}")
        return jsonify({'status': 'fail', 'message': f'Error: {str(e)}'})

# ========== ENDPOINT REALTIME ABSENSI ==========

@app.route('/api/attendance_data')
@admin_required
def get_attendance_data():
    """Get attendance data from CSV for realtime display with debugging"""
    try:
        attendance_data = []
        users = load_users()
        
        # Debug: Check if file exists and is readable
        if not os.path.exists(ATTENDANCE_FILE):
            logger.warning(f"Attendance file does not exist: {ATTENDANCE_FILE}")
            return jsonify({
                'status': 'success',
                'attendance_data': [],
                'total_count': 0,
                'timestamp': datetime.now().isoformat(),
                'debug_info': 'Attendance file does not exist'
            })
        
        # Check file size
        file_size = os.path.getsize(ATTENDANCE_FILE)
        logger.info(f"Attendance file size: {file_size} bytes")
        
        # Create a mapping of NIM to nama_lengkap for faster lookup
        nim_to_name = {}
        for username, user_data in users.items():
            if user_data['role'] == 'student':
                nim_to_name[user_data['nim']] = user_data['nama_lengkap']
        
        with open(ATTENDANCE_FILE, 'r', newline='', encoding='utf-8') as f:
            reader = csv.reader(f)
            rows = list(reader)
            
        logger.info(f"Total rows in attendance file: {len(rows)}")
        
        if len(rows) <= 1:  # Only header or empty
            return jsonify({
                'status': 'success',
                'attendance_data': [],
                'total_count': 0,
                'timestamp': datetime.now().isoformat(),
                'debug_info': f'File has {len(rows)} rows (including header)'
            })
        
        # Skip header and process data
        for i, row in enumerate(rows[1:], 1):
            if len(row) >= 3:
                nim = row[0].strip()
                tanggal = row[1].strip()
                waktu = row[2].strip()
                
                # Get nama_lengkap from users data
                nama = nim_to_name.get(nim, f'Unknown ({nim})')
                
                attendance_data.append({
                    'nim': nim,
                    'nama': nama,
                    'tanggal': tanggal,
                    'waktu': waktu
                })
            else:
                logger.warning(f"Row {i} has insufficient columns: {row}")
        
        logger.info(f"Processed {len(attendance_data)} attendance records")
        
        return jsonify({
            'status': 'success',
            'attendance_data': attendance_data,
            'total_count': len(attendance_data),
            'timestamp': datetime.now().isoformat(),
            'debug_info': f'Successfully loaded {len(attendance_data)} records from {len(rows)-1} data rows'
        })
        
    except Exception as e:
        logger.error(f"Error getting attendance data: {e}")
        return jsonify({
            'status': 'error',
            'message': f'Error: {str(e)}',
            'debug_info': f'Exception occurred while reading attendance file'
        })

@app.route('/api/debug_attendance')
@admin_required
def debug_attendance():
    """Debug endpoint to check attendance file status"""
    try:
        debug_info = {
            'file_exists': os.path.exists(ATTENDANCE_FILE),
            'file_path': ATTENDANCE_FILE,
            'attendance_dir_exists': os.path.exists(ATTENDANCE_DIR),
            'attendance_dir_path': ATTENDANCE_DIR,
            'current_time': datetime.now().isoformat()
        }
        
        if os.path.exists(ATTENDANCE_FILE):
            debug_info['file_size'] = os.path.getsize(ATTENDANCE_FILE)
            debug_info['file_readable'] = os.access(ATTENDANCE_FILE, os.R_OK)
            debug_info['file_writable'] = os.access(ATTENDANCE_FILE, os.W_OK)
            
            # Read file content
            try:
                with open(ATTENDANCE_FILE, 'r', newline='', encoding='utf-8') as f:
                    reader = csv.reader(f)
                    rows = list(reader)
                    debug_info['total_rows'] = len(rows)
                    debug_info['header'] = rows[0] if rows else None
                    debug_info['last_5_rows'] = rows[-5:] if len(rows) > 1 else []
            except Exception as e:
                debug_info['read_error'] = str(e)
        
        return jsonify({
            'status': 'success',
            'debug_info': debug_info
        })
        
    except Exception as e:
        return jsonify({
            'status': 'error',
            'message': str(e)
        })
    
@app.route('/api/test_attendance', methods=['POST'])
@admin_required
def test_attendance():
    """Test endpoint to manually add attendance"""
    try:
        nim = request.form.get('nim', 'TEST001')
        
        # Test mark_attendance function
        success = mark_attendance(nim)
        
        return jsonify({
            'status': 'success' if success else 'fail',
            'message': f'Test attendance for {nim}: {"Success" if success else "Failed"}',
            'timestamp': datetime.now().isoformat()
        })
        
    except Exception as e:
        return jsonify({
            'status': 'error',
            'message': str(e)
        })
        
@app.route('/api/export_attendance')
@admin_required
def export_attendance():
    """Export attendance data as CSV file"""
    try:
        if not os.path.exists(ATTENDANCE_FILE):
            # Create empty CSV with headers
            with open(ATTENDANCE_FILE, 'w', newline='', encoding='utf-8') as f:
                writer = csv.writer(f)
                writer.writerow(['NIM', 'Tanggal', 'Waktu'])
        
        # Generate filename with timestamp
        timestamp = datetime.now().strftime('%Y%m%d_%H%M%S')
        export_filename = f'absensi_export_{timestamp}.csv'
        
        return send_file(
            ATTENDANCE_FILE,
            as_attachment=True,
            download_name=export_filename,
            mimetype='text/csv'
        )
        
    except Exception as e:
        logger.error(f"Error exporting attendance: {e}")
        flash('Gagal mengexport data absensi', 'error')
        return redirect(url_for('admin_panel'))

@app.route('/api/attendance_stats')
@admin_required
def get_attendance_stats():
    """Get attendance statistics"""
    try:
        stats = {
            'today_attendance': 0,
            'this_week_attendance': 0,
            'this_month_attendance': 0,
            'unique_students_today': set(),
            'unique_students_week': set(),
            'unique_students_month': set()
        }
        
        today = datetime.now().date()
        week_start = today - timedelta(days=today.weekday())
        month_start = today.replace(day=1)
        
        if os.path.exists(ATTENDANCE_FILE):
            with open(ATTENDANCE_FILE, 'r', newline='', encoding='utf-8') as f:
                reader = csv.reader(f)
                next(reader, None)  # Skip header
                
                for row in reader:
                    if len(row) >= 3:
                        nim = row[0]
                        attendance_date = datetime.strptime(row[1], '%Y-%m-%d').date()
                        
                        # Today's attendance
                        if attendance_date == today:
                            stats['today_attendance'] += 1
                            stats['unique_students_today'].add(nim)
                        
                        # This week's attendance
                        if attendance_date >= week_start:
                            stats['this_week_attendance'] += 1
                            stats['unique_students_week'].add(nim)
                        
                        # This month's attendance
                        if attendance_date >= month_start:
                            stats['this_month_attendance'] += 1
                            stats['unique_students_month'].add(nim)
        
        # Convert sets to counts
        stats['unique_students_today'] = len(stats['unique_students_today'])
        stats['unique_students_week'] = len(stats['unique_students_week'])
        stats['unique_students_month'] = len(stats['unique_students_month'])
        
        return jsonify({
            'status': 'success',
            'stats': stats,
            'timestamp': datetime.now().isoformat()
        })
        
    except Exception as e:
        logger.error(f"Error getting attendance stats: {e}")
        return jsonify({
            'status': 'error',
            'message': f'Error: {str(e)}'
        })

@app.route('/api/latest_attendance')
@admin_required
def get_latest_attendance():
    """Get latest attendance entries (last 10)"""
    try:
        attendance_data = []
        users = load_users()
        
        # Create a mapping of NIM to nama_lengkap
        nim_to_name = {}
        for username, user_data in users.items():
            if user_data['role'] == 'student':
                nim_to_name[user_data['nim']] = user_data['nama_lengkap']
        
        if os.path.exists(ATTENDANCE_FILE):
            with open(ATTENDANCE_FILE, 'r', newline='', encoding='utf-8') as f:
                reader = csv.reader(f)
                next(reader, None)  # Skip header
                
                rows = list(reader)
                # Get last 10 entries
                latest_rows = rows[-10:] if len(rows) > 10 else rows
                latest_rows.reverse()  # Show newest first
                
                for row in latest_rows:
                    if len(row) >= 3:
                        nim = row[0]
                        tanggal = row[1]
                        waktu = row[2]
                        nama = nim_to_name.get(nim, 'Tidak Dikenal')
                        
                        attendance_data.append({
                            'nim': nim,
                            'nama': nama,
                            'tanggal': tanggal,
                            'waktu': waktu
                        })
        
        return jsonify({
            'status': 'success',
            'latest_attendance': attendance_data,
            'timestamp': datetime.now().isoformat()
        })
        
    except Exception as e:
        logger.error(f"Error getting latest attendance: {e}")
        return jsonify({
            'status': 'error',
            'message': f'Error: {str(e)}'
        })

@app.route('/api/check_new_attendance')
@admin_required
def check_new_attendance():
    """Check if there are new attendance entries since last check"""
    try:
        last_check = request.args.get('last_check')
        if not last_check:
            return jsonify({'status': 'error', 'message': 'Parameter last_check diperlukan'})
        
        last_check_time = datetime.fromisoformat(last_check.replace('Z', '+00:00'))
        new_entries = 0
        
        if os.path.exists(ATTENDANCE_FILE):
            with open(ATTENDANCE_FILE, 'r', newline='', encoding='utf-8') as f:
                reader = csv.reader(f)
                next(reader, None)  # Skip header
                
                for row in reader:
                    if len(row) >= 3:
                        try:
                            entry_datetime = datetime.strptime(f"{row[1]} {row[2]}", '%Y-%m-%d %H:%M:%S')
                            if entry_datetime > last_check_time:
                                new_entries += 1
                        except ValueError:
                            continue
        
        return jsonify({
            'status': 'success',
            'new_entries': new_entries,
            'has_new_data': new_entries > 0,
            'timestamp': datetime.now().isoformat()
        })
        
    except Exception as e:
        logger.error(f"Error checking new attendance: {e}")
        return jsonify({
            'status': 'error',
            'message': f'Error: {str(e)}'
        })

@app.route('/api/student_attendance/<string:nim>')
@admin_required
def get_student_attendance(nim):
    """Get attendance history for specific student"""
    try:
        attendance_data = []
        users = load_users()
        
        # Find student name
        student_name = None
        for username, user_data in users.items():
            if user_data.get('nim') == nim and user_data['role'] == 'student':
                student_name = user_data['nama_lengkap']
                break
        
        if not student_name:
            return jsonify({
                'status': 'error',
                'message': 'Mahasiswa tidak ditemukan'
            })
        
        if os.path.exists(ATTENDANCE_FILE):
            with open(ATTENDANCE_FILE, 'r', newline='', encoding='utf-8') as f:
                reader = csv.reader(f)
                next(reader, None)  # Skip header
                
                for row in reader:
                    if len(row) >= 3 and row[0] == nim:
                        attendance_data.append({
                            'nim': nim,
                            'nama': student_name,
                            'tanggal': row[1],
                            'waktu': row[2]
                        })
        
        # Sort by date and time (newest first)
        attendance_data.sort(key=lambda x: datetime.strptime(f"{x['tanggal']} {x['waktu']}", '%Y-%m-%d %H:%M:%S'), reverse=True)
        
        return jsonify({
            'status': 'success',
            'student_name': student_name,
            'nim': nim,
            'attendance_data': attendance_data,
            'total_attendance': len(attendance_data),
            'timestamp': datetime.now().isoformat()
        })
        
    except Exception as e:
        logger.error(f"Error getting student attendance: {e}")
        return jsonify({
            'status': 'error',
            'message': f'Error: {str(e)}'
        })

@app.route('/api/attendance_summary')
@admin_required
def get_attendance_summary():
    """Get daily attendance summary for the current week"""
    try:
        today = datetime.now().date()
        week_start = today - timedelta(days=today.weekday())  # Monday
        
        summary = {}
        for i in range(7):  # 7 days in a week
            day = week_start + timedelta(days=i)
            summary[day.strftime('%Y-%m-%d')] = {
                'date': day.strftime('%Y-%m-%d'),
                'day_name': day.strftime('%A'),
                'total_attendance': 0,
                'unique_students': set()
            }
        
        if os.path.exists(ATTENDANCE_FILE):
            with open(ATTENDANCE_FILE, 'r', newline='', encoding='utf-8') as f:
                reader = csv.reader(f)
                next(reader, None)  # Skip header
                
                for row in reader:
                    if len(row) >= 3:
                        try:
                            attendance_date = datetime.strptime(row[1], '%Y-%m-%d').date()
                            date_str = attendance_date.strftime('%Y-%m-%d')
                            
                            if date_str in summary:
                                summary[date_str]['total_attendance'] += 1
                                summary[date_str]['unique_students'].add(row[0])
                        except ValueError:
                            continue
        
        # Convert sets to counts and format response
        weekly_summary = []
        for date_str, data in summary.items():
            data['unique_students'] = len(data['unique_students'])
            weekly_summary.append(data)
        
        return jsonify({
            'status': 'success',
            'weekly_summary': weekly_summary,
            'week_start': week_start.strftime('%Y-%m-%d'),
            'week_end': (week_start + timedelta(days=6)).strftime('%Y-%m-%d'),
            'timestamp': datetime.now().isoformat()
        })
        
    except Exception as e:
        logger.error(f"Error getting attendance summary: {e}")
        return jsonify({
            'status': 'error',
            'message': f'Error: {str(e)}'
        })

if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=5000)