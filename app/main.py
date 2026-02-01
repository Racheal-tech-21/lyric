from fastapi import FastAPI
import socket

app = FastAPI()

@app.get("/")
def read_root():
    return {
        "status": "running",
        "version": "1.0.1",
        "host": socket.gethostname()
    }

@app.get("/health")
def health():
    #return {"ok": True}
