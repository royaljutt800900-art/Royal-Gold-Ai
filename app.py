
from flask import Flask, jsonify, request
from flask_cors import CORS

app = Flask(__name__)
CORS(app)

# Royal Gold AI - Demo Backend
# This backend does not connect to MT5 or place real trades.

account = {
    "balance": 5605.42,
    "profit": 0.0,
    "open_trades": 0,
    "mode": "signals",
    "bot_enabled": False
}

@app.route("/")
def home():
    return jsonify({
        "app": "Royal Gold AI",
        "status": "Backend is running",
        "mode": "Demo only"
    })


@app.route("/api/status", methods=["GET"])
def status():
    return jsonify(account)


@app.route("/api/mode", methods=["POST"])
def change_mode():
    data = request.get_json(silent=True) or {}
    mode = data.get("mode")

    allowed_modes = ["signals", "semi", "full"]

    if mode not in allowed_modes:
        return jsonify({"error": "Invalid trading mode"}), 400

    account["mode"] = mode

    return jsonify({
        "success": True,
        "mode": account["mode"]
    })


@app.route("/api/bot", methods=["POST"])
def bot_control():
    data = request.get_json(silent=True) or {}
    enabled = data.get("enabled")

    if not isinstance(enabled, bool):
        return jsonify({"error": "enabled must be true or false"}), 400

    account["bot_enabled"] = enabled

    return jsonify({
        "success": True,
        "bot_enabled": account["bot_enabled"],
        "message": "Dashboard state changed only. No MT5 trading."
    })


@app.route("/api/risk", methods=["POST"])
def calculate_risk():
    data = request.get_json(silent=True) or {}

    try:
        risk_percent = float(data.get("risk_percent"))
        stop_loss = float(data.get("stop_loss"))
        take_profit = float(data.get("take_profit"))
    except (TypeError, ValueError):
        return jsonify({"error": "Please provide valid numbers"}), 400

    if not (0 < risk_percent <= 1):
        return jsonify({"error": "Risk must be above 0 and at most 1%"}), 400

    if stop_loss <= 0 or take_profit <= 0:
        return jsonify({"error": "SL and TP must be above zero"}), 400

    risk_amount = account["balance"] * risk_percent / 100
    reward_amount = risk_amount * take_profit / stop_loss

    return jsonify({
        "balance": account["balance"],
        "risk_percent": risk_percent,
        "planned_loss": round(risk_amount, 2),
        "potential_reward": round(reward_amount, 2),
        "risk_reward": round(take_profit / stop_loss, 2)
    })


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=False)
