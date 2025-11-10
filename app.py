from flask import Flask, render_template, request, redirect, url_for, jsonify
import json
import os
from datetime import datetime
from uuid import uuid4

DATA_FILE = "data.json"

app = Flask(__name__)

# --- helpers لتحميل وحفظ البيانات ---
def load_data():
    if not os.path.exists(DATA_FILE):
        return []
    with open(DATA_FILE, "r", encoding="utf-8") as f:
        try:
            return json.load(f)
        except:
            return []

def save_data(items):
    with open(DATA_FILE, "w", encoding="utf-8") as f:
        json.dump(items, f, ensure_ascii=False, indent=2)

# --- المسارات ---
@app.route("/")
def index():
    items = load_data()
    q = request.args.get("q", "").strip().lower()
    if q:
        items = [it for it in items if q in it.get("name","").lower() or q in it.get("category","").lower()]
    return render_template("index.html", items=items, q=q)

@app.route("/tool/<id>")
def tool_detail(id):
    items = load_data()
    item = next((it for it in items if it["id"] == id), None)
    if not item:
        return "Tool not found", 404
    return render_template("tool.html", item=item)

@app.route("/add", methods=["GET", "POST"])
def add_tool():
    if request.method == "POST":
        name = request.form.get("name","").strip()
        category = request.form.get("category","").strip()
        desc = request.form.get("description","").strip()
        price = request.form.get("price","").strip()
        if not name:
            return "Name required", 400
        items = load_data()
        new_item = {
            "id": str(uuid4()),
            "name": name,
            "category": category,
            "description": desc,
            "price": price,
            "created": datetime.utcnow().isoformat()
        }
        items.insert(0, new_item)
        save_data(items)
        return redirect(url_for("index"))
    return render_template("add.html")

@app.route("/api/tools")
def api_tools():
    items = load_data()
    return jsonify(items)

@app.route("/api/add", methods=["POST"])
def api_add():
    data = request.get_json() or {}
    name = data.get("name")
    if not name:
        return {"error":"name required"}, 400
    items = load_data()
    new_item = {
        "id": str(uuid4()),
        "name": name,
        "category": data.get("category",""),
        "description": data.get("description",""),
        "price": data.get("price",""),
        "created": datetime.utcnow().isoformat()
    }
    items.insert(0, new_item)
    save_data(items)
    return new_item, 201

# صفحة بسيطة للتأكيد إن السيرفر شغال
@app.route("/ping")
def ping():
    return "ok"

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
