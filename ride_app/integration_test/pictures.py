"""Saves the pictures that the ride tests send, into shots/."""
import os
from http.server import BaseHTTPRequestHandler, HTTPServer


class Save(BaseHTTPRequestHandler):
    def do_POST(self):
        data = self.rfile.read(int(self.headers["Content-Length"] or 0)) if self.headers["Content-Length"] else self.chunks()
        with open(os.path.join("shots", os.path.basename(self.path)), "wb") as f:
            f.write(data)
        self.send_response(200)
        self.send_header("Content-Length", "0")
        self.end_headers()

    def chunks(self):
        out = b""
        while size := int(self.rfile.readline().strip() or b"0", 16):
            out += self.rfile.read(size)
            self.rfile.readline()
        self.rfile.readline()
        return out

    def log_message(self, *args):
        pass


HTTPServer(("0.0.0.0", 9999), Save).serve_forever()
