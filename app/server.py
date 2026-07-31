from datetime import datetime
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlparse
import json
import os


ROOT_DIR = Path(__file__).resolve().parents[1]
LOG_FILE = ROOT_DIR / "logs" / "app.log"
LOG_FILE.parent.mkdir(parents=True, exist_ok=True)


def write_log(level: str, method: str, path: str, status: int, client: str) -> None:
    timestamp = datetime.now().astimezone().isoformat(timespec="seconds")
    message = (
        f"{timestamp} "
        f"level={level} "
        f"method={method} "
        f"path={path} "
        f"status={status} "
        f"client={client}\n"
    )

    with LOG_FILE.open("a", encoding="utf-8") as file:
        file.write(message)


class RequestHandler(BaseHTTPRequestHandler):
    def send_json(self, status: int, data: dict, level: str = "INFO") -> None:
        body = json.dumps(data, ensure_ascii=False).encode("utf-8")

        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

        write_log(
            level=level,
            method=self.command,
            path=self.path,
            status=status,
            client=self.client_address[0],
        )

    def do_GET(self) -> None:
        parsed = urlparse(self.path)

        if parsed.path == "/health":
            self.send_json(
                200,
                {
                    "status": "ok",
                    "service": "linux-service-lab",
                },
            )

        elif parsed.path == "/hello":
            params = parse_qs(parsed.query)
            name = params.get("name", ["Linux"])[0]

            self.send_json(
                200,
                {
                    "message": f"Hello, {name}!",
                },
            )

        elif parsed.path == "/error":
            self.send_json(
                500,
                {
                    "error": "simulated server error",
                },
                level="ERROR",
            )

        else:
            self.send_json(
                404,
                {
                    "error": "not found",
                    "path": parsed.path,
                },
                level="WARN",
            )

    def log_message(self, format: str, *args) -> None:
        pass


def main() -> None:
    port = int(os.getenv("PORT", "8000"))
    server = ThreadingHTTPServer(("0.0.0.0", port), RequestHandler)

    print(f"Server listening on http://0.0.0.0:{port}", flush=True)

    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nServer stopped")
    finally:
        server.server_close()


if __name__ == "__main__":
    main()
