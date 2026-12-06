from flask import Flask, jsonify


app = Flask(__name__)


@app.get("/")
def index():
    return jsonify(
        application="Harshith@Dec7 Secure Web Application",
        message="Nginx successfully reached the private Flask service.",
        status="running",
    )


@app.get("/health")
def health():
    return jsonify(service="flask-app", status="healthy"), 200


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
