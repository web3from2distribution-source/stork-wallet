from html.parser import HTMLParser
from pathlib import Path
import subprocess
import sys
import tempfile


ROOT = Path(__file__).resolve().parents[1]


class InlineScripts(HTMLParser):
    def __init__(self):
        super().__init__()
        self.scripts = []
        self.current = None

    def handle_starttag(self, tag, attrs):
        if tag == "script":
            attributes = dict(attrs)
            self.current = None if attributes.get("src") else []

    def handle_data(self, data):
        if self.current is not None:
            self.current.append(data)

    def handle_endtag(self, tag):
        if tag == "script":
            if self.current is not None:
                self.scripts.append("".join(self.current))
            self.current = None


def main():
    html = (ROOT / "index.html").read_text()
    parser = InlineScripts()
    parser.feed(html)
    parser.close()
    if parser.current is not None:
        raise ValueError("unterminated inline script")

    for index, script in enumerate(parser.scripts, start=1):
        with tempfile.NamedTemporaryFile("w", suffix=".js", encoding="utf-8") as source:
            source.write(script)
            source.flush()
            subprocess.run(["node", "--check", source.name], check=True)
        print(f"Inline script {index}: syntax OK")

    subprocess.run(["node", "--check", str(ROOT / "vendor/qrcode.min.js")], check=True)
    print("vendor/qrcode.min.js: syntax OK")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, subprocess.CalledProcessError) as exc:
        print(f"FAIL: {exc}", file=sys.stderr)
        sys.exit(1)
