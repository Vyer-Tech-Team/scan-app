/// Centralized API configuration.
///
/// `kStudentLensBaseUrl` points at `http://localhost:8000`. In dev, the
/// phone reaches this via `adb reverse tcp:8000 tcp:8000` — see README.
/// For production this constant will be replaced by a real base URL.
const String kStudentLensBaseUrl = 'http://localhost:8000';
