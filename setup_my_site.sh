#!/bin/bash
set -e

# 1) تحديث النظام وتثبيت بايثون والأدوات
apt update && apt upgrade -y
apt install -y python3 python3-pip python3-venv curl git nano

# 2) إنشاء مجلد المشروع
cd /root
rm -rf my_site
mkdir -p my_site
cd my_site

# 3) إنشاء البيئة الافتراضية وتفعيلها ثم تثبيت Flask
python3 -m venv venv
# activate for the current shell session
source venv/bin/activate
pip install --upgrade pip
pip install flask

# 4) إنشاء ملفات المشروع (app.py + templates + static + start.sh)
cat > app.py <<'PY'
from flask import Flask, render_template, jsonify, request

app = Flask(__name__)

@app.route("/")
def index():
    return render_template("index.html")

@app.route("/about")
def about():
    return render_template("about.html")

@app.route("/api/hello", methods=["GET"])
def api_hello():
    name = request.args.get("name", "friend")
    return jsonify({"message": f"Hello, {name}! from your Flask app."})

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=False)
PY

mkdir -p templates static

cat > templates/index.html <<'HTML'
<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <title>مرحبا — موقعي الصغير</title>
  <link rel="stylesheet" href="/static/style.css">
</head>
<body>
  <div class="card">
    <h1>أهلاً بيك!</h1>
    <p>ده مشروع بسيط شغال على موبايلك باستخدام Flask داخل Termux/Debian.</p>
    <a href="/about">عنّي</a>
    <hr>
    <p>API example: <code>/api/hello?name=Ahmed</code></p>
  </div>
</body>
</html>
HTML

cat > templates/about.html <<'HTML'
<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <title>عنّي</title>
  <link rel="stylesheet" href="/static/style.css">
</head>
<body>
  <div class="card">
    <h1>عنّي</h1>
    <p>اسمي Ahmed — هذا مشروع تعليمي لتعلّم Flask وتشغيل خوادم بسيطة على الهاتف.</p>
    <a href="/">الصفحة الرئيسية</a>
  </div>
</body>
</html>
HTML

cat > static/style.css <<'CSS'
body {
  background:#0f1720;
  color:#e6eef6;
  font-family: "Arial", sans-serif;
  display:flex;
  align-items:center;
  justify-content:center;
  height:100vh;
  margin:0;
}
.card{
  background: #0b1220;
  padding:22px;
  border-radius:10px;
  box-shadow: 0 6px 18px rgba(0,0,0,0.6);
  max-width:520px;
  text-align:center;
}
a { color:#7dd3fc; text-decoration:none; font-weight:600; }
code { background:#081224; padding:6px 8px; border-radius:6px; color:#c7f9ff; }
CSS

cat > start.sh <<'SH2'
#!/data/data/com.termux/files/usr/bin/bash
cd "$(dirname "$0")"
source venv/bin/activate
echo "Starting Flask app on 0.0.0.0:5000 ..."
python3 app.py
SH2

chmod +x start.sh

# 5) إنهاء: تعليمات للمستخدم
deactivate || true
echo ""
echo "Setup finished."
echo "To run the site:"
echo "  cd /root/my_site"
echo "  source venv/bin/activate"
echo "  ./start.sh"
echo ""
echo "ثم افتح من متصفح الجهاز: http://<IP_of_phone>:5000  (استخدم hostname -I لمعرفة IP)"
