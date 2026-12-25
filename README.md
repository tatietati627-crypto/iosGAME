# ACID & NITROGEN

Оригинальный нативный 2D кооперативный puzzle platformer для **iPhone** и **iPad** (горизонтальная ориентация), созданный на **Swift + SpriteKit + SwiftUI** с автоматической сборкой `.ipa` через **GitHub Actions**.

## Основные особенности

- **Два оригинальных героя:**
  - **ACID** (фиолетовый светящийся герой): безопасно проходит кислотные зоны, растворяет треснутые фиолетовые стены (`DISSOLVE`), активирует кислотные клапаны (`Acid Valve`).
  - **NITROGEN** (зелёный светящийся крио-герой): безопасно проходит холодные зоны, создаёт временные ледяные платформы (`ICE`), охлаждает и активирует крио-ядра (`Cryo Core`).
- **5 тематических миров и 10 уникальных уровней:**
  1. **Acid Laboratory** — *Chemical Welcome*, *Dissolve Protocol*
  2. **Nitrogen Factory** — *Frost Bridge*, *Dual Conveyors*
  3. **Crystal Caverns** — *Split Paths*, *Prism Chamber*
  4. **Toxic Jungle** — *Canopy Relay*, *Spore Vault*
  5. **Frozen Reactor** — *Coolant Labyrinth*, *Equilibrium Core*
- **Механики:** кнопки, рычаги, кислотные клапаны, крио-ядра, двери, движущиеся платформы и лифты, лазерные барьеры, растворяемые стены, временные ледяные платформы, секретные зоны и реликвии, коллекционные кристаллы, парные порталы.
- **Управление:** поддержка двух режимов — **1P Switch** (переключение между героями) и **2P Co-op** (одновременная игра вдвоём на одном экране iPhone/iPad).
- **Графика и звук:** оригинальные фоны всех 5 миров и главного меню, иконка 1024×1024, анимированные персонажи со свечением, частицы `SKEmitterNode`, 11 оригинальных WAV звуковых эффектов и тактильный отклик (`UIImpactFeedbackGenerator`).
- **Полный интерфейс:** Главное меню, Выбор мира, Выбор уровня, Игровой экран с адаптивным HUD, Пауза, Завершение уровня, Проигрыш, Коллекционные предметы/реликвии, Настройки.
- **Сохранение прогресса:** автоматическое сохранение пройденных уровней, звёзд, лучшего времени, собранных кристаллов и секретов в `UserDefaults`.

## Структура проекта

```text
AcidAndNitrogen/
  App/          # Точка входа SwiftUI и маршрутизация экранов
  Audio/        # SoundManager (AVAudioPlayer + Haptics)
  GameEngine/   # SpriteKit: GameScene, CharacterNode, TextureFactory, ParticleFactory
  Models/       # GameModels, LevelCatalog (5 миров, 10 уровней), GameState
  UI/           # Theme, MainMenu, WorldSelect, LevelSelect, GameHUD, Overlays
  Resources/    # Assets.xcassets (иконка и фоны), Sounds (*.wav), Info.plist
Tests/
  AcidAndNitrogenTests/  # XCTest-проверки уровней, границ и сохранений
scripts/
  prepare_assets.py      # Упаковка графики в Assets.xcassets
  generate_sounds.py     # Генерация оригинальных WAV звуков
  validate_levels.py     # Валидация уровней, ассетов и звуков
project.yml              # Спецификация XcodeGen
.github/workflows/ios-build.yml  # Автоматическая сборка IPA
```

## Автоматическая сборка `.ipa` через GitHub Actions

### 1. Автоматический запуск после `push`
Каждый `push` в ветку `main` автоматически запускает workflow **Build iOS IPA** (`.github/workflows/ios-build.yml`) на macOS runner (`macos-15` с Xcode 16).

### 2. Ручной запуск
1. Откройте репозиторий на GitHub → вкладка **Actions**.
2. Слева выберите **Build iOS IPA**.
3. Нажмите **Run workflow** → при необходимости выберите `export_method` (`ad-hoc`, `development`, `app-store-connect`) → **Run workflow**.

### 3. Где скачать готовый `.ipa`
1. Откройте завершённый запуск workflow во вкладке **Actions**.
2. Прокрутите вниз до раздела **Artifacts**.
3. Скачайте:
   - **`ACID-NITROGEN-iOS.ipa`** — собранный файл приложения;
   - **`ios-build-logs`** — логи сборки, валидации и список содержимого `.ipa`.

Workflow проверяет наличие и ненулевой размер `ACID-NITROGEN-iOS.ipa` и **падает с ошибкой**, если файл отсутствует или пустой.

## Режимы подписи приложения

### Режим A — без Apple Developer credentials (включён по умолчанию)
Если секреты подписи не заданы:
- Выполняется полная Release-компиляция и архивация для `generic/platform=iOS`.
- Собранный `.app` упаковывается в `ACID-NITROGEN-iOS.ipa` (неподписанная проверочная сборка).
- **Важно:** неподписанный `.ipa` **нельзя** установить напрямую на обычный iPhone/iPad без последующей подписи (через Apple Developer credentials ниже, либо сторонние инструменты подписи вроде Sideloadly / AltStore).

### Режим B — с Apple Developer credentials (полностью подписанный `.ipa`)
Добавьте следующие **GitHub Secrets** в *Settings → Secrets and variables → Actions*:

| Имя секрета | Описание |
| --- | --- |
| `IOS_CERTIFICATE_BASE64` | Сертификат подписи `.p12`, закодированный в Base64 |
| `IOS_CERTIFICATE_PASSWORD` | Пароль от `.p12` сертификата |
| `IOS_PROVISIONING_PROFILE_BASE64` | Provisioning Profile (`.mobileprovision`) для `com.acidandnitrogen.game`, закодированный в Base64 |
| `APPLE_TEAM_ID` | 10-символьный Team ID из Apple Developer Portal |
| `IOS_KEYCHAIN_PASSWORD` | *(Опционально)* пароль временной связки ключей в CI |

Как только эти 4 обязательных секрета добавлены, workflow автоматически переключается в **Режим B**, импортирует сертификат и профиль, подписывает приложение и экспортирует готовый к установке подписанный `ACID-NITROGEN-iOS.ipa`.

## Локальная проверка уровней и ассетов

```bash
python3 scripts/validate_levels.py
```

Для открытия проекта локально в Xcode (на macOS):

```bash
brew install xcodegen
xcodegen generate --spec project.yml
open AcidAndNitrogen.xcodeproj
```