"""Small PDF helper for tools/release-cv.ps1, run through uv (no system Python needed).

  uv run --no-project --with pypdf python tools/pdf-tool.py pages <pdf>
  uv run --no-project --with pypdfium2 python tools/pdf-tool.py render <pdf> <out-dir> [scale]

`pages` prints the page count. `render` writes page-1.png, page-2.png, ... into out-dir.
"""
import sys
from pathlib import Path


def pages(pdf: str) -> None:
    import pypdf

    print(len(pypdf.PdfReader(pdf).pages))


def write_png(path: Path, width: int, height: int, stride: int, rgb: bytes) -> None:
    """Minimal RGB PNG writer (stdlib only, so Pillow isn't needed)."""
    import struct
    import zlib

    row = width * 3
    raw = b"".join(b"\x00" + rgb[y * stride : y * stride + row] for y in range(height))

    def chunk(kind: bytes, data: bytes) -> bytes:
        body = kind + data
        return struct.pack(">I", len(data)) + body + struct.pack(">I", zlib.crc32(body))

    ihdr = struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0)
    path.write_bytes(
        b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(raw, 6)) + chunk(b"IEND", b"")
    )


def render(pdf: str, out_dir: str, scale: float = 1.5) -> None:
    import pypdfium2 as pdfium

    out = Path(out_dir)
    out.mkdir(parents=True, exist_ok=True)
    doc = pdfium.PdfDocument(pdf)
    for i in range(len(doc)):
        path = out / f"page-{i + 1}.png"
        bmp = doc[i].render(scale=scale, rev_byteorder=True)  # 3 bytes per pixel, RGB order
        if bmp.n_channels != 3:
            sys.exit(f"unexpected bitmap format: {bmp.n_channels} channels")
        write_png(path, bmp.width, bmp.height, bmp.stride, bytes(bmp.buffer))
        print(path)


if __name__ == "__main__":
    cmd, args = sys.argv[1], sys.argv[2:]
    if cmd == "pages":
        pages(args[0])
    elif cmd == "render":
        render(args[0], args[1], float(args[2]) if len(args) > 2 else 1.5)
    else:
        sys.exit(f"unknown command: {cmd}")
