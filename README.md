# assessment_scanner

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Development

### Scan-test-to-create-template flow

The "Scan a Test" home-screen action POSTs to the StudentLens backend at
`http://localhost:8000`. On a connected Android phone, route phone-local
traffic to the dev Mac via ADB reverse:

```bash
adb -s <device-id> reverse tcp:8000 tcp:8000
```

The backend must be running before you scan. The v2 backend uses Postgres
via Docker Compose:

```bash
cd ~/Desktop/StudentLens
docker compose up -d            # starts Postgres on host:5433
.venv/bin/python -m uvicorn app.main:app --reload
```

Verify reachability from the phone via:

```bash
adb -s <device-id> shell curl -s http://localhost:8000/health
# {"status":"ok"}
```
