import os
from flask import Flask, jsonify

app = Flask(__name__)


@app.get("/")
def index():
    return jsonify(
        message="Hello from the AKS platform",
        environment=os.getenv("APP_ENV", "local"),
    )


@app.get("/healthz")
def healthz():
    return jsonify(status="ok")
