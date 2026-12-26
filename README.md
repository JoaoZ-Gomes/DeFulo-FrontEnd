# DeFulo — App

App Flutter offline-first de gestão rural do DeFulo. Detalhes da sincronização em `README_SYNC.md`.

## Rodar localmente

```bash
cp .env.example .env
flutter pub get
flutter run --dart-define-from-file=.env
```

| Variável | Uso |
|---|---|
| `API_BASE_URL` | Endereço do backend. Padrão: `http://localhost:8080` |

Para produção, use um arquivo separado: `flutter build appbundle --dart-define-from-file=.env.prod`.
A versão de release ainda é assinada com a chave de debug (`android/app/build.gradle.kts`);
configure a chave definitiva antes de publicar na loja.

## Verificações

```bash
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test
```

## Branches e contribuição

`main` é produção e `dev` é integração. Veja [CONTRIBUTING.md](CONTRIBUTING.md).
