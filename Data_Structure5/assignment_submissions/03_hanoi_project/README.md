# 문제3 제출용 폴더 (자유주제)

이 폴더는 기존 하노이 프로젝트를 문제3 제출용으로 분리한 복사본입니다.

## 구성

- `app.py`: Flask 백엔드 (C 라이브러리 호출)
- `c_lib/hanoi.c`: C 로직 코드
- `static/`, `templates/`: 웹 UI/인터랙션
- `requirements.txt`: Python 의존성

## 실행

```bash
python app.py
```

포트가 충돌하면:

```bash
HOST=127.0.0.1 PORT=5051 python app.py
```
