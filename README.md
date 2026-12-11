# ритм — habit tracker

Минималистичный Flutter-каркас приложения привычек с локальным хранением, базовой аналитикой и демонстрационной freemium-моделью.

## Структура проекта

```text
lib/
├── core/
│   ├── constants/app_strings.dart
│   ├── di/providers.dart
│   ├── router/app_router.dart
│   ├── services/notification_service.dart
│   ├── theme/{app_colors,app_theme}.dart
│   ├── utils/secure_token_store.dart
│   └── widgets/{app_card,app_shell,press_scale,primary_button}.dart
├── features/
│   ├── analytics/presentation/analytics_screen.dart
│   ├── habits/
│   │   ├── data/
│   │   │   ├── local/app_database.dart
│   │   │   └── repositories/drift_habit_repository.dart
│   │   ├── domain/
│   │   │   ├── models/{habit.dart,check_in.dart}
│   │   │   ├── repositories/habit_repository.dart
│   │   │   ├── use_cases/habit_use_cases.dart
│   │   │   └── streak_calculator.dart
│   │   └── presentation/
│   │       ├── {habit_detail_screen.dart,habits_screen.dart}
│   │       └── widgets/habit_tile.dart
│   ├── home/presentation/{home_screen.dart,widgets/progress_ring.dart}
│   ├── onboarding/presentation/onboarding_screen.dart
│   ├── profile/presentation/profile_screen.dart
│   └── subscription/
│       ├── domain/{feature.dart,subscription_repository.dart}
│       └── presentation/paywall_screen.dart
└── main.dart
test/
└── features/{habits/streak_calculator_test.dart,subscription/feature_access_test.dart}
```

Файлы `*.freezed.dart`, `*.g.dart` и `app_database.g.dart` создаются генераторами.

## Запуск

Требуются Flutter 3.47+ и Dart 3.13+.

```powershell
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
flutter test
```

На первом запуске приложение покажет onboarding и сохранит локальные демо-привычки. Тёмная тема включена по умолчанию. Drift хранит привычки и чек-ины в SQLite; Freezed описывает сериализуемые модели. Подписочный репозиторий пока демонстрационный: покупка переключает Pro только до закрытия приложения и не списывает деньги.

## Что подключить дальше

1. RevenueCat: продукты, 7-дневный trial, entitlement Pro и восстановление покупок.
2. Supabase: аккаунты, синхронизация, резервное копирование и RLS.
3. Push-сообщения: серверные напоминания, сегментация и обработка разрешений.
4. Виджеты iOS/Android: дневной прогресс и быстрый чек-ин.
5. Экспорт CSV/JSON и миграции схемы при изменении модели.
