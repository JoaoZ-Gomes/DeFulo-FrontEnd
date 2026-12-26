/// URL do backend, definida por ambiente no build:
/// `flutter run --dart-define-from-file=.env` (modelo em `.env.example`).
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8080',
);
