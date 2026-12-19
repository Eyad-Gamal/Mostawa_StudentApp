# Mostawa Student App — Backend API Integration Status

> **Status: 100% Live Production — Zero Remaining API Gaps & Zero Mock/Stub Code**  
> **Live Production Base URL:** `https://scorpio-server.tail7c581d.ts.net:8443/api/v1`  
> **Health Check:** `https://scorpio-server.tail7c581d.ts.net:8443/up`  
> **Reference Contract:** `Mostawa-backend/MOSTAWA_API_REFERENCE.md` (API `v1`)

All Student App modules connect exclusively to the live production Mostawa Laravel 12 REST API v1 backend. Zero mock repositories, zero stub widgets (`StubDataBadge` deleted), zero demo toggles, and zero mock runtime flags (`USE_MOCK_API`, `USE_AUTH_STUBS`, `showStubBadges`) remain in `lib/`.

## Live Student App Endpoints

| Module | Live API v1 Endpoints |
|---|---|
| **Authentication & OTP Reset** | `POST /auth/login`, `POST /auth/password/otp/request`, `POST /auth/password/otp/verify`, `POST /auth/password/reset`, `POST /auth/refresh`, `POST /auth/logout`, `POST /auth/logout-all`, `GET / POST / DELETE /device-tokens`, `DELETE /device-tokens/{id}` |
| **Profile, Avatar & Notifications** | `GET / PATCH /profile`, `PATCH /profile/locale`, `PUT /profile/password`, `POST / DELETE /profile/avatar`, `GET /avatars/{userId}`, `GET / PATCH /profile/notification-preferences`, `GET /notifications`, `PATCH /notifications/read-all`, `PATCH /notifications/{id}/read`, `DELETE /notifications/{id}`, `GET /concept-tags` |
| **Home, Schedule & Calendar** | `GET /student/home`, `GET /student/schedule`, `GET /student/calendar` |
| **Attendance & Dynamic QR** | `GET /student/attendance`, `GET /student/attendance/by-subject`, `POST /student/attendance/scan-qr` |
| **Quizzes & Anti-Cheat** | `GET /student/quizzes`, `GET /student/quizzes/{id}`, `POST /student/quizzes/{id}/start`, `PATCH /student/quizzes/{id}/autosave`, `POST /student/quiz-attempts/{attemptId}/focus-lost`, `POST /student/quizzes/{id}/submit`, `GET /student/quizzes/{id}/results`, `GET /student/quizzes/{id}/review` |
| **Assignments** | `GET /student/assignments`, `GET /student/assignments/{id}`, `POST /student/assignments/{id}/submit`, `PUT / DELETE /student/assignments/{id}/submission`, `GET /student/assignments/{id}/attachment`, `GET /student/assignments/{id}/submission/download` |
| **Grades, Learning Gaps & Tuition** | `GET /student/grades`, `GET /student/tasks-and-grades`, `GET /student/learning-gaps`, `GET /student/learning-gaps/subjects/{subjectId}`, `GET /student/tuition` |

## Production Runtime Configuration

- **Single Production Mode:** All builds connect directly to `AppConfig.apiBaseUrl` (default `https://scorpio-server.tail7c581d.ts.net:8443/api/v1`).
- **Environment Override:**
  ```bash
  --dart-define=API_BASE_URL=https://scorpio-server.tail7c581d.ts.net:8443/api/v1
  ```
