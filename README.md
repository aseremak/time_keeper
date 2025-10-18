# TimeKeeper - Aplikacja do zarządzania czasem używania aplikacji

Aplikacja Flutter do monitorowania i ograniczania czasu używania aplikacji na Androidzie.

## Funkcjonalności

- ✅ Monitorowanie czasu używania aplikacji
- ✅ Ustawianie limitów czasu dla poszczególnych aplikacji
- ✅ Automatyczne blokowanie aplikacji po przekroczeniu limitu
- ✅ Statystyki użycia (dzisiejsze)
- ✅ Nakładka blokująca po przekroczeniu limitu

## Wymagania

- Flutter SDK (>= 3.4.3)
- Android Studio lub VS Code z rozszerzeniem Flutter
- Urządzenie Android lub emulator (minSDK: 21, targetSDK: 33+)

## Architektura

### Flutter (Dart)
- `lib/models/app_info.dart` - Model danych aplikacji
- `lib/services/app_monitor_service.dart` - Serwis komunikacji z natywnym kodem
- `lib/screens/home_screen.dart` - Główny ekran aplikacji

### Android (Kotlin)
- `UsageStatsHelper.kt` - Pobieranie statystyk użycia aplikacji
- `AppMonitorAccessibilityService.kt` - Monitorowanie aktywnej aplikacji
- `BlockOverlayService.kt` - Wyświetlanie nakładki blokującej
- `MainActivity.kt` - MethodChannel do komunikacji z Flutter

## Instalacja i uruchomienie

### 1. Sklonuj repozytorium i zainstaluj zależności

```bash
cd time_keeper
flutter pub get
```

### 2. Uruchom aplikację

```bash
flutter run
```

### 3. Przyznaj wymagane uprawnienia

Po uruchomieniu aplikacji musisz przyznać 3 uprawnienia:

#### a) **Statystyki użycia** (Usage Stats)
- Dotknij "Statystyki użycia"
- Znajdź "TimeKeeper" na liście
- Włącz przełącznik

#### b) **Dostępność** (Accessibility Service)
- Dotknij "Dostępność"
- Znajdź "TimeKeeper" na liście usług dostępności
- Włącz usługę
- Potwierdź w dialogu

#### c) **Wyświetlanie na wierzchu** (Draw Over Other Apps)
- Dotknij "Wyświetlanie na wierzchu"
- Znajdź "TimeKeeper"
- Włącz uprawnienie

Po przyznaniu wszystkich uprawnień wróć do aplikacji i dotknij "Sprawdź uprawnienia ponownie".

## Jak używać

1. **Zobacz listę aplikacji** - Aplikacja automatycznie pobierze listę zainstalowanych aplikacji wraz z dzisiejszym czasem użycia

2. **Ustaw limit** - Dotknij aplikację lub ikonę + aby ustawić limit w minutach (np. 60 = 1 godzina)

3. **Edytuj limit** - Dotknij aplikację z limitem aby zmienić limit lub go usunąć

4. **Monitorowanie** - Aplikacja automatycznie monitoruje użycie. Gdy przekroczysz limit, zobaczysz ekran blokady

## Jak działa blokowanie?

1. **AccessibilityService** monitoruje którą aplikację aktualnie używasz
2. Gdy otworzysz aplikację z przekroczonym limitem, serwis wykrywa to zdarzenie
3. **OverlayService** wyświetla pełnoekranową nakładkę blokującą
4. Użytkownik widzi komunikat i może wrócić do ekranu głównego

## Ograniczenia

- **Blokowanie nie jest 100% skuteczne** - doświadczeni użytkownicy mogą obejść zabezpieczenia (np. wyłączając Accessibility Service)
- **Tylko Android** - iOS nie pozwala na takie głębokie integracje systemowe
- **Wymaga uprawnień** - użytkownik musi ręcznie przyznać wszystkie uprawnienia
- **Limity resetują się o północy** - statystyki są dzienne

## Rozwój aplikacji

### Możliwe ulepszenia

- [ ] Tygodniowe i miesięczne statystyki
- [ ] Wykres użycia w czasie
- [ ] Możliwość ustawienia harmonogramu (np. blokuj Facebooka między 9-17)
- [ ] Tryb fokusa (zablokuj wszystko oprócz wybranych aplikacji)
- [ ] Export statystyk do CSV
- [ ] Ikony aplikacji (zamiast placeholder)
- [ ] Dark mode
- [ ] Powiadomienia przed przekroczeniem limitu (np. "Zostało 5 minut")

### Struktura kodu natywnego

```
android/app/src/main/kotlin/com/timeKeeper/time_keeper/
├── MainActivity.kt                        # MethodChannel
├── UsageStatsHelper.kt                    # API do statystyk
├── AppMonitorAccessibilityService.kt      # Monitoring aktywnej aplikacji
└── BlockOverlayService.kt                 # Nakładka blokująca
```

## Debugowanie

### Sprawdź logi Androida

```bash
flutter logs
# lub
adb logcat | grep -E "TimeKeeper|AppMonitor|BlockOverlay|UsageStats"
```

### Typowe problemy

**Problem:** Aplikacje nie pojawiają się na liście
- **Rozwiązanie:** Sprawdź czy nadano uprawnienie "Statystyki użycia"

**Problem:** Aplikacja nie blokuje się mimo przekroczenia limitu
- **Rozwiązanie:** Sprawdź czy Accessibility Service jest włączony w ustawieniach

**Problem:** Nakładka się nie wyświetla
- **Rozwiązanie:** Sprawdź czy nadano uprawnienie "Wyświetlanie na wierzchu"

## Licencja

Ten projekt to przykładowa implementacja edukacyjna.

## Autor

Utworzone z pomocą Claude Code
