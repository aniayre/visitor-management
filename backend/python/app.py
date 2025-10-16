import os, re, cv2, pytesseract
import numpy as np   # ✅ THIS IS IMPORTANT
from flask import Flask, request, jsonify
from flask_cors import CORS
from PIL import Image
from datetime import datetime
from werkzeug.utils import secure_filename
import traceback
import mysql.connector
import base64
import pymysql
from flask import send_from_directory

# -------------------- CONFIG --------------------
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
BACKEND_DIR = os.path.abspath(os.path.join(BASE_DIR, ".."))
KNOWN_FACES_DIR = os.path.join(BACKEND_DIR, "stored_images")
UPLOAD_FOLDER = os.path.join(BASE_DIR, "uploads")
UPLOAD_FOLDER = "uploads/vehicles"
os.makedirs(UPLOAD_FOLDER, exist_ok=True)
os.makedirs(KNOWN_FACES_DIR, exist_ok=True)

ALLOWED_EXTENSIONS = {"png", "jpg", "jpeg", "webp"}

app = Flask(__name__)

# ✅ Global CORS (works for all routes)
CORS(app, supports_credentials=True, resources={
    r"/*": {
        "origins": ["http://localhost:8100"],
        "allow_headers": ["Content-Type", "Authorization"],
        "methods": ["GET", "POST", "PUT", "DELETE", "OPTIONS"]
    }
})
# Allow large images
app.config['MAX_CONTENT_LENGTH'] = 50 * 1024 * 1024  # 50 MB

# ----------------- MySQL Connection -----------------
def get_db_connection():
    return pymysql.connect(
        host="localhost",
        user="root",
        password="Aniket@1003",
        database="schvisitor",
        cursorclass=pymysql.cursors.DictCursor
    )

# -------------------- HELPERS --------------------
def allowed_file(filename: str) -> bool:
    return "." in filename and filename.rsplit(".", 1)[1].lower() in ALLOWED_EXTENSIONS


def preprocess_variants(path):
    """Generate multiple preprocessed versions of the image for OCR"""
    img = cv2.imread(path)
    if img is None:
        return []

    img = cv2.resize(img, (1000, int(img.shape[0] * (1000 / img.shape[1]))))
    gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)

    variants = [gray]

    # Adaptive threshold
    thresh = cv2.adaptiveThreshold(
        gray, 255, cv2.ADAPTIVE_THRESH_GAUSSIAN_C,
        cv2.THRESH_BINARY, 31, 15
    )
    variants.append(thresh)

    # Inverted threshold
    variants.append(cv2.bitwise_not(thresh))

    # Gaussian blur + threshold
    blur = cv2.GaussianBlur(gray, (3, 3), 0)
    _, binary = cv2.threshold(blur, 0, 255, cv2.THRESH_BINARY + cv2.THRESH_OTSU)
    variants.append(binary)

    return variants


def run_ocr(path):
    """Run OCR on all variants and merge results"""
    text_results = []
    for variant in preprocess_variants(path):
        text = pytesseract.image_to_string(variant, lang="eng")
        if text:
            text_results.append(text)
    return "\n".join(text_results)


def detect_id_type(text):
    t = text.upper()

    if "INCOME TAX DEPARTMENT" in t or "PERMANENT ACCOUNT NUMBER CARD" in t or re.search(r"\b[A-Z]{5}\d{4}[A-Z]\b", t):
        return "PAN Card"
    if "AADHAAR" in t or "GOVERNMENT OF INDIA" in t or re.search(r"\b\d{4}\s?\d{4}\s?\d{4}\b", t):
        return "Aadhaar Card"
    if "ELECTION COMMISSION OF INDIA" in t or "VOTER" in t or "ELECTOR" in t or re.search(r"\b[A-Z]{3}\s?\d{7}\b", t):
        return "Voter ID"
    if "INDIAN UNION DRIVING LICENCE" in t or "TRANSPORT" in t or re.search(r"\b[A-Z]{2}\d{2}\s?\d{11}\b", t):
        return "Driving Licence"
    if "PASSPORT" in t or "REPUBLIC OF INDIA" in t or re.search(r"\b[A-Z]\d{7}\b", t):
        return "Passport"

    return "Unknown"


def extract_name(lines, id_number=None, id_type=None):
    clean_lines = [ln.strip() for ln in lines if ln.strip()]

    def is_name_candidate(ln: str) -> bool:
        if not ln or re.search(r"\d", ln):
            return False
        if re.search(r"(GOVERNMENT|REPUBLIC|INDIA|CARD|ELECTION|PASSPORT|DOB|YEAR|MALE|FEMALE|MINISTRY|UNION)", ln.upper()):
            return False
        words = ln.split()
        if not (1 < len(words) <= 4):
            return False
        return all(re.match(r"^[A-Za-z.']+$", w) for w in words)

    # Aadhaar – first valid candidate
    if id_type == "Aadhaar Card":
        for ln in clean_lines:
            if is_name_candidate(ln):
                return ln.title()

    # PAN – name usually above number
    if id_type == "PAN Card" and id_number:
        for i, ln in enumerate(clean_lines):
            if id_number.replace(" ", "") in ln.replace(" ", "") and i > 0:
                prev = clean_lines[i - 1]
                if is_name_candidate(prev):
                    return prev.title()

    # Context search near ID number
    if id_number:
        for i, ln in enumerate(clean_lines):
            if id_number.replace(" ", "") in ln.replace(" ", ""):
                window = clean_lines[max(0, i - 2): i + 3]
                for w in window:
                    if is_name_candidate(w):
                        return w.title()

    # Look for lines after keywords
    for i, ln in enumerate(clean_lines):
        if re.search(r"(NAME|S/O|D/O|W/O|FATHER|MOTHER)", ln.upper()):
            if i + 1 < len(clean_lines) and is_name_candidate(clean_lines[i + 1]):
                return clean_lines[i + 1].title()

    # Fallback: longest candidate
    candidates = [l for l in clean_lines if is_name_candidate(l)]
    if candidates:
        return max(candidates, key=len).title()

    return ""


def extract_details(text, id_type):
    lines = [l.strip() for l in text.splitlines() if l.strip()]
    joined = " ".join(lines).upper()

    id_number = ""
    patterns = {
        "Voter ID": r"\b[A-Z]{3}\s?\d{7}\b",
        "PAN Card": r"\b[A-Z]{5}\d{4}[A-Z]\b",
        "Aadhaar Card": r"\b\d{4}\s?\d{4}\s?\d{4}\b",
        "Passport": r"\b[A-Z]\d{7}\b",
        "Driving Licence": r"\b[A-Z]{2}\d{2}\s?\d{11}\b"
    }

    if id_type in patterns:
        m = re.search(patterns[id_type], joined)
        if m:
            id_number = m.group(0).replace(" ", "")

    name = extract_name(lines, id_number, id_type)
    return {"name": name, "idType": id_type, "idNumber": id_number}

    try:
        data = request.json
        photo_b64 = data.get("photo")
        if not photo_b64:
            return jsonify({"success": False, "error": "No photo provided"})

        # Decode image
        img_data = base64.b64decode(photo_b64)
        np_arr = np.frombuffer(img_data, np.uint8)
        img = cv2.imdecode(np_arr, cv2.IMREAD_COLOR)

        # Detect face
        face_locations = face_recognition.face_locations(img)
        if not face_locations:
            return jsonify({"success": False, "error": "No face detected"})

        face_encoding = face_recognition.face_encodings(img, face_locations)[0]

        # Search in DB
        with mysql.connector.connect(
            host="localhost", user="root",
            password="Aniket@1003", database="visitor_db"
        ) as conn:
            cursor = conn.cursor(dictionary=True)
            cursor.execute("SELECT id, name, email, phone, encoding FROM visitors")
            visitors = cursor.fetchall()

        best_match = None
        best_distance = 0.6  # threshold

        for visitor in visitors:
            stored_encoding = np.frombuffer(visitor["encoding"], dtype=np.float64)
            distance = np.linalg.norm(stored_encoding - face_encoding)
            if distance < best_distance:
                best_match = visitor
                best_distance = distance

        if best_match:
            return jsonify({"success": True, "visitor": best_match})
        return jsonify({"success": False, "error": "No match found"})

    except Exception as e:
        return jsonify({"success": False, "error": str(e)})

@app.route("/process-id", methods=["POST", "OPTIONS"])
def process_id():
    if request.method == "OPTIONS":
        # Preflight response
        return jsonify({"status": "ok"}), 200

    if "id_image" not in request.files:
        return jsonify({"success": False, "error": "No file uploaded"}), 200

    file = request.files["id_image"]
    if not file or file.filename == "":
        return jsonify({"success": False, "error": "Empty filename"}), 200
    if not allowed_file(file.filename):
        return jsonify({"success": False, "error": "Unsupported file type"}), 200

    temp_file = os.path.join(
        UPLOAD_FOLDER,
        f"tmp_{datetime.now().strftime('%Y%m%d%H%M%S_%f')}_{secure_filename(file.filename)}"
    )
    file.save(temp_file)

    try:
        variants = preprocess_variants(temp_file)
        if not variants:
            return jsonify({"success": False, "error": "Unreadable image"}), 200

        custom_config = r"--oem 3 --psm 6"
        all_text = []
        for v in variants:
            txt = pytesseract.image_to_string(
                Image.fromarray(v), lang="eng", config=custom_config
            )
            if txt:
                all_text.append(txt)

        ocr_text = "\n".join(set("\n".join(all_text).splitlines()))
        ocr_text = re.sub(r"[^A-Z0-9\s:/-]", "", ocr_text.upper())

        id_type = detect_id_type(ocr_text)
        extracted = extract_details(ocr_text, id_type)

        return jsonify({"success": True, "data": extracted, "ocrPreview": ocr_text[:500]}), 200

    except Exception as e:
        print("[ERROR] /process-id:", e)
        traceback.print_exc()
        return jsonify({"success": False, "error": "Internal error", "detail": str(e)}), 200

    finally:
        if os.path.exists(temp_file):
            os.remove(temp_file)

@app.route("/uploads/vehicles/<filename>")
def serve_vehicle_image(filename):
    return send_from_directory(os.path.join(UPLOAD_FOLDER, "vehicles"), filename)

@app.route("/ocr-vehicle", methods=["POST"])
def ocr_vehicle():
    if "image" not in request.files:
        return jsonify({"success": False, "message": "No image uploaded"}), 400

    file = request.files["image"]
    filename = secure_filename(file.filename)
    save_path = os.path.join(UPLOAD_FOLDER, filename)
    file.save(save_path)

    # Read image
    img = cv2.imread(save_path)
    gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)

    # OCR
    text = pytesseract.image_to_string(gray)

    # Regex for vehicle number (India format: XX00XX0000)
    match = re.search(r"[A-Z]{2}\s?\d{2}\s?[A-Z]{1,2}\s?\d{1,4}", text)
    vehicle_number = match.group().replace(" ", "") if match else None

    return jsonify({
        "success": True,
        "vehicleNumber": vehicle_number,
        "imageUrl": save_path.replace("\\", "/")
    })


# -------------------- APP ENTRY --------------------
if __name__ == "__main__":
    print(f"[INFO] Known faces folder: {KNOWN_FACES_DIR}")
    app.run(host="0.0.0.0", port=5000, debug=True)
