import ctypes
import os
import platform
from pathlib import Path

from flask import Flask, jsonify, render_template, request

BASE_DIR = Path(__file__).resolve().parent
BUILD_DIR = BASE_DIR / "build"


def _library_name() -> str:
	system = platform.system().lower()
	if system == "windows":
		return "hanoi.dll"
	if system == "darwin":
		return "libhanoi.dylib"
	return "libhanoi.so"


def _load_library() -> ctypes.CDLL:
	lib_path = BUILD_DIR / _library_name()
	if not lib_path.exists():
		raise RuntimeError(
			f"공유 라이브러리가 없습니다: {lib_path}. 먼저 C 라이브러리를 빌드하세요."
		)

	lib = ctypes.CDLL(str(lib_path))
	lib.get_hanoi_moves.argtypes = [ctypes.c_int, ctypes.POINTER(ctypes.c_int)]
	lib.get_hanoi_moves.restype = ctypes.POINTER(ctypes.c_int)
	lib.free_hanoi_moves.argtypes = [ctypes.POINTER(ctypes.c_int)]
	lib.free_hanoi_moves.restype = None
	return lib


app = Flask(__name__)
libhanoi = _load_library()


@app.route("/")
def index():
	return render_template("index.html")


@app.route("/api/hanoi")
def api_hanoi():
	n_raw = request.args.get("n", "3")
	try:
		n = int(n_raw)
	except ValueError:
		return jsonify({"error": "n은 정수여야 합니다."}), 400

	if n < 1 or n > 10:
		return jsonify({"error": "발표용 데모를 위해 n은 1~10만 허용합니다."}), 400

	move_count = ctypes.c_int(0)
	ptr = libhanoi.get_hanoi_moves(n, ctypes.byref(move_count))
	if not ptr:
		return jsonify({"error": "경로 계산에 실패했습니다."}), 500

	count = move_count.value
	moves = []
	try:
		for i in range(count):
			src = ptr[i * 2]
			dst = ptr[i * 2 + 1]
			moves.append({"from": int(src), "to": int(dst)})
	finally:
		libhanoi.free_hanoi_moves(ptr)

	return jsonify({"n": n, "count": count, "moves": moves})


if __name__ == "__main__": #로컬 호스트로 먼저 시작하게 하는 부분
	host = os.getenv("HOST", "127.0.0.1")
	port = int(os.getenv("PORT", "5051"))
	app.run(host=host, port=port, debug=True)
