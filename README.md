# Guvenli Sehrim

Hazirlayan: Sarya Buse CAN

Turkiye vatandasinin cevre guvenligi odakli, 5 kamu API'sini tek uygulamada toplayan full-stack proje:

- AFAD deprem
- MGM hava
- IBB AQI
- Vakit namaz
- TCMB doviz

## Monorepo Yapisi

- `backend/`: Node.js + Express proxy, TTL cache, cron refresh
- `mobile/`: Flutter + Provider + Hive offline cache, 7 ekran
- `test-pipeline/seri-2/`: PRD + rubric + ogrenci gorevleri

## Hizli Baslangic

### 1) Backend

```bash
cd backend
cp .env.example .env
npm install
npm run dev
```

API tabani: `http://localhost:4000/api`

Ornek endpointler:

- `GET /api/sistem`
- `GET /api/deprem`
- `GET /api/hava?sehir=Istanbul`
- `GET /api/kalite`
- `GET /api/namaz?sehir=Istanbul`
- `GET /api/doviz`

### 2) Mobile (Flutter)

```bash
cd mobile
flutter pub get
flutter run
```

Notlar:

- Android emulator icin backend adresi varsayilan olarak `http://10.0.2.2:4000/api`.
- Proje klasorunde Turkce karakter oldugu icin bazi Gradle/Flutter ortamlari APK build asamasinda sorun cikarabilir. Gerekirse klasoru ASCII bir path'e tasiyip build alin.

### 3) Docker (opsiyonel)

```bash
docker compose up --build
```

## Dogrulama Komutlari

```bash
cd mobile
flutter analyze
flutter test
```

```bash
cd backend
npm start
```

## Maestro Smoke

Maestro kritik akislari:

- `test-pipeline/seri-2/maestro/00-launch.yaml`
- `test-pipeline/seri-2/maestro/01-navigation.yaml`
- `test-pipeline/seri-2/maestro/02-offline-cache.yaml`
- `test-pipeline/seri-2/maestro/03-theme-switch.yaml`

Ornek calistirma:

```bash
maestro test test-pipeline/seri-2/maestro/00-launch.yaml
maestro test test-pipeline/seri-2/maestro/01-navigation.yaml
maestro test test-pipeline/seri-2/maestro/02-offline-cache.yaml
maestro test test-pipeline/seri-2/maestro/03-theme-switch.yaml
```
