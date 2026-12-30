# Nizam ul Madaris

Multi-tenant SaaS platform for madrasas, with Urdu (RTL) and English support.

**Status:** in active development. Several modules are still being completed.

## Stack

| Layer | Technology |
|---|---|
| Backend | Django 6.1, Django REST Framework, SimpleJWT |
| Data | PostgreSQL 15 (three database roles), Redis 7 |
| Background work | Celery worker and Celery beat |
| File safety | ClamAV scanning of uploads |
| Mobile and web | Flutter, Riverpod, Dio, go_router |
| Services | Firebase, Google sign-in, SMTP, Safepay, SMS gateway, S3 (production) |

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for modules, tenancy and roles.

---

# Setup

Plan for several hours on a first installation. The steps depend on each other, so follow them in order. Commands are for Windows PowerShell, run from the repository root unless a step says otherwise.

## 1. Machine requirements

- Windows 10 or 11, 64-bit, with virtualisation enabled in BIOS/UEFI
- 16 GB RAM recommended (ClamAV alone needs about 3 GB)
- About 40 GB of free disk space
- A stable internet connection for large downloads

## 2. Install the toolchain

1. **WSL 2**, then restart the computer:

   ```powershell
   wsl --install
   ```

2. **Docker Desktop** with the WSL 2 backend. Give it at least 6 GB of memory and 4 CPUs (`%UserProfile%\.wslconfig`, or Docker Desktop settings).
3. **Git** and **Python 3.12** or newer (used to generate keys).
4. **JDK 17**.
5. **Flutter 3.44** (Dart 3.12.2 or newer), added to `PATH`.
6. **Android Studio**. In the SDK Manager install:
   - Android SDK Platform 36
   - Android SDK Build-Tools and Platform-Tools
   - Android SDK Command-line Tools
   - NDK (Side by side) and CMake
   - Android Emulator, plus one system image with Google Play services
7. Accept licences and confirm that every item is green:

   ```powershell
   flutter doctor --android-licenses
   ```

   ```powershell
   flutter doctor -v
   ```

## 3. Create the external accounts

The application will not be complete without these. Keep every downloaded file and key private.

### 3.1 Firebase

1. Create a Firebase project.
2. Add an Android app with package name `com.nizamulmadaris.app`.
3. Download `google-services.json` to `frontend/flutter_app/android/app/`. The file `google-services.json.example` shows the expected shape.
4. Run `flutterfire configure` to replace the placeholders in `lib/firebase_options.dart`.
5. In **Project settings > Service accounts**, generate a private key and save it as `backend/django_api/firebase/serviceAccountKey.json`.
6. Enable Cloud Messaging.

### 3.2 Google sign-in

1. In Google Cloud Console, configure the OAuth consent screen.
2. Create a **Web** client ID and an **Android** client ID.
3. The Android client needs your debug SHA-1:

   ```powershell
   keytool -list -v -keystore "$env:USERPROFILE\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
   ```

4. Put the Web client ID in `GOOGLE_SERVER_CLIENT_ID` in each file under `frontend/flutter_app/config/`, and in `GOOGLE_OAUTH_CLIENT_ID` in `.env`.

### 3.3 Other services

- **SMTP** account for verification and password reset email
- **Safepay** sandbox account for subscription payments (public key, secret key, webhook secret, and a public HTTPS address for webhooks)
- **SMS** provider (Twilio or an HTTP gateway) for parent communication
- **AWS S3** bucket, for production only

## 4. Configure the environment

```powershell
Copy-Item .env.example .env
```

Fill in every value. Generate the secrets on your own machine:

```powershell
python -c "import secrets; print(secrets.token_urlsafe(64))"
```

```powershell
python -c "import base64,os; print(base64.urlsafe_b64encode(os.urandom(32)).decode())"
```

```powershell
python -c "import secrets; print(secrets.token_hex(32))"
```

Choose four different database passwords (superuser, application, owner, platform). The same application, owner and platform passwords must appear inside the three database URLs. If you lose `FIELD_ENCRYPTION_KEY`, encrypted identity data cannot be recovered.

## 5. Start the infrastructure

```powershell
docker compose build
```

```powershell
docker compose up -d db redis clamav
```

ClamAV downloads its virus signatures on first start. Wait until all three containers report `healthy`; this can take more than ten minutes:

```powershell
docker compose ps
```

The database roles are created only when the database volume is first initialised. If a password was wrong at that moment, correct it inside PostgreSQL with `ALTER ROLE`.

## 6. Create the database schema

Migrations are generated on your machine. Every app must be named:

```powershell
docker compose run --rm backend python manage.py makemigrations identity tenants membership verification references students teachers academics attendance examinations fees finance subscriptions files notifications announcements complaints analytics discovery portfolio library guardian_comm common
```

Read the generated files, then apply them:

```powershell
docker compose run --rm backend python manage.py migrate
```

## 7. Create the platform administrator

```powershell
docker compose run --rm backend python manage.py createsuperuser
```

When asked for the account type, enter `admin`.

## 8. Start the backend

```powershell
docker compose up -d
```

Health check: <http://localhost:8000/health/>. Follow the logs while testing:

```powershell
docker compose logs -f backend celery-worker
```

## 9. Load roles and permissions

Sign in at <http://localhost:8000/admin/> and create, in this order:

1. A platform role with code `super_admin`, then a platform role assignment for your administrator.
2. Tenant roles: `owner_admin`, `academic_manager`, `finance_manager`, `staff_manager`, `attendance_marker`, `teacher`, `viewer`.
3. Permission definitions, then the role permissions that link them to each tenant role.

A new madrasa can register from the app, and must be verified by the platform administrator before it can use its workspace.

## 10. Run the Flutter app

```powershell
cd frontend/flutter_app
```

```powershell
flutter pub get
```

**Web (admin panel):**

```powershell
flutter run -d chrome --web-port 3000 --dart-define-from-file=config/dev_chrome.json
```

**Android emulator** (the host machine is reached at `10.0.2.2`):

```powershell
flutter run --dart-define-from-file=config/dev_android_emulator.json
```

**Physical Android phone** (enable Developer options and USB debugging first):

```powershell
adb reverse tcp:8000 tcp:8000
```

```powershell
flutter run --dart-define-from-file=config/dev_android_physical.json
```

## Troubleshooting

| Symptom | Check |
|---|---|
| `clamav` stays `starting` | Docker memory, and the internet connection for signature download |
| `password authentication failed` | Passwords in `.env` match those used when the database volume was created |
| `port is already allocated` | Set `API_PORT` in `.env` and use the same port in the Flutter config files |
| Gradle build fails | JDK 17, SDK Platform 36, NDK, and a real `google-services.json` |
| Google sign-in returns an error | Package name, SHA-1 and the Web client ID |
| Emulator cannot reach the API | Use `10.0.2.2`, not `localhost` |

## Production notes

Set `DJANGO_ENV=production` and `DEBUG=False`, serve behind an HTTPS reverse proxy, set `TRUSTED_PROXY_IPS`, use S3 for files, supply your own release signing key, and replace `runserver` with `gunicorn`.

## License

Proprietary, all rights reserved. See [LICENSE](LICENSE). Ref: NM-LTGEF
