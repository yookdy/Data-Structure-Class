# Hanoi Tower Demo (C + Flask + JS)

발표용 일회성 데모 프로젝트입니다.

## Render 배포 (추천)

이 프로젝트는 C 공유 라이브러리를 사용하므로, Render 빌드 단계에서 Linux용 라이브러리(`libhanoi.so`)를 컴파일해야 합니다.

### 1) GitHub에 업로드

아래 파일들이 포함된 상태로 push 합니다.

- `app.py`
- `c_lib/hanoi.c`
- `templates/index.html`
- `static/app.js`
- `static/style.css`
- `requirements.txt`
- `render.yaml`

### 2) Render에서 생성

1. Render 로그인
2. New + -> Blueprint
3. GitHub 저장소 연결
4. `render.yaml` 자동 인식 후 배포

### 3) 수동 생성(원하면)

Web Service 기준 설정값:

- Runtime: Python
- Build Command:
  - `pip install -r requirements.txt`
  - `mkdir -p build`
  - `gcc -shared -fPIC c_lib/hanoi.c -o build/libhanoi.so`
- Start Command:
  - `gunicorn app:app --bind 0.0.0.0:$PORT`

### 4) 배포 확인

- 메인: `https://<render-url>/`
- API: `https://<render-url>/api/hanoi?n=4`

참고: 무료 플랜은 슬립이 걸릴 수 있어 첫 접속이 몇 초 느릴 수 있습니다.

## 1) C 공유 라이브러리 빌드

macOS/Linux:

```bash
mkdir -p build
cc -shared -fPIC c_lib/hanoi.c -o build/libhanoi.dylib
```

Linux라면 출력 파일명을 `build/libhanoi.so`로 바꾸면 됩니다.

Windows (MinGW 예시):

```bash
mkdir build
gcc -shared -o build/hanoi.dll c_lib/hanoi.c
```

## 2) Python 실행 환경

```bash
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

## 3) 서버 실행

```bash
python app.py
```

기본 주소: `http://localhost:5000`

외부에서 접속하려면 같은 네트워크에서 내 IP로 접속:

```bash
HOST=0.0.0.0 PORT=5000 python app.py
```

예: `http://<내IP>:5000`

## API 예시

`GET /api/hanoi?n=4`

응답:

```json
{
  "n": 4,
  "count": 15,
  "moves": [
    {"from": 1, "to": 2},
    {"from": 1, "to": 3}
  ]
}
```
