import os

import redis
from flask import Flask, jsonify, request

app = Flask(__name__)
db = redis.Redis(host=os.environ.get("REDIS_HOST", "localhost"), port=6379,
                 socket_connect_timeout=2)


@app.get("/health")
def health():
    return jsonify(status="ok")


@app.get("/")
def index():
    return jsonify(message="Welcome", visits=db.incr("visits"))


@app.post("/reset")
def reset():
    if request.headers.get("X-Admin-Token") != os.environ["ADMIN_TOKEN"]:
        return jsonify(error="forbidden"), 403
    db.set("visits", 0)
    return jsonify(message="counter reset")


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
