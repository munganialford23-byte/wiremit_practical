from flask import Flask, request, jsonify
from fee import calculate_fee

app = Flask(__name__)

# Simple in-memory storage for demo - works without DB setup
customers = {1: {"id": 1, "full_name": "Tino Moyo"}, 2: {"id": 2, "full_name": "Chipo Ncube"}}
recipients = {1: {"id": 1, "customer_id": 1, "full_name": "Chipo Moyo"}}
transfers = []
next_id = [1]

@app.route("/health")
def health():
    return jsonify({"status": "ok"})

@app.route("/transfers", methods=["POST"])
def create_transfer():
    data = request.get_json() or {}
    customer_id = data.get("customerId")
    recipient_id = data.get("recipientId")
    amount = data.get("amount")

    if customer_id not in customers:
        return jsonify({"error": "Customer not found"}), 400
    rec = recipients.get(recipient_id)
    if not rec or rec["customer_id"] != customer_id:
        return jsonify({"error": "Recipient does not belong to this customer"}), 400
    if not isinstance(amount, (int, float)) or amount < 10 or amount > 1000:
        return jsonify({"error": "Amount must be between 10 and 1000"}), 400

    fee = calculate_fee(amount)
    total = round(amount + fee, 2)
    t = {"id": next_id[0], "customerId": customer_id, "recipientId": recipient_id,
         "amount": amount, "fee": fee, "total": total, "status": "PENDING"}
    transfers.append(t)
    next_id[0] += 1
    return jsonify(t), 201

@app.route("/transfers/<int:tid>")
def get_transfer(tid):
    for t in transfers:
        if t["id"] == tid:
            return jsonify(t)
    return jsonify({"error": "Transfer not found"}), 404

@app.route("/transfers/<int:tid>/cancel", methods=["PATCH"])
def cancel_transfer(tid):
    for t in transfers:
        if t["id"] == tid:
            if t["status"] != "PENDING":
                return jsonify({"error": "Only PENDING transfers can be cancelled"}), 409
            t["status"] = "CANCELLED"
            return jsonify(t)
    return jsonify({"error": "Transfer not found"}), 404

@app.route("/customers/<int:cid>/transfers")
def list_customer_transfers(cid):
    result = [t for t in transfers if t["customerId"] == cid]
    status = request.args.get("status")
    if status:
        result = [t for t in result if t["status"] == status]
    result.sort(key=lambda x: x["id"], reverse=True)
    return jsonify(result)

if __name__ == "__main__":
    app.run(debug=True)
