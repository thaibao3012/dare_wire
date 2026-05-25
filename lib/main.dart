import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/dare_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'domain/models/game_session.dart';
import 'domain/models/settings_model.dart';
import 'domain/services/game_controller.dart';
import 'domain/services/sensor_service.dart';
import 'domain/services/av_service.dart';
import 'presentation/home/home_screen.dart';
import 'presentation/game/game_screen.dart';
import 'presentation/game/explosion_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  // Keep the screen awake during gameplay (per Assumptions in spec).
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('en', 'US'),
        Locale('vi', 'VN'),
        Locale('es', 'ES'),
      ],
      fallbackLocale: const Locale('en', 'US'),
      path: 'assets/translations',
      child: const SensorBombApp(),
    ),
  );
}

class SensorBombApp extends StatefulWidget {
  const SensorBombApp({super.key});

  @override
  State<SensorBombApp> createState() => _SensorBombAppState();
}

class _SensorBombAppState extends State<SensorBombApp> {
  /// Settings notifier — drives theme toggle reactively.
  final ValueNotifier<SettingsModel> _settingsNotifier = ValueNotifier(
    SettingsModel.defaults,
  );

  @override
  void dispose() {
    _settingsNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<SettingsModel>(
      valueListenable: _settingsNotifier,
      builder: (context, settings, _) {
        return MaterialApp(
          title: 'Sensor Bomb',
          debugShowCheckedModeBanner: false,
          theme: settings.isDarkMode ? AppTheme.darkTheme : AppTheme.lightTheme,
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          home: GameFlow(settingsNotifier: _settingsNotifier),
        );
      },
    );
  }
}

/// Top-level stateful widget that manages navigation between
/// HomeScreen → GameScreen → ExplosionScreen.
///
/// This keeps game logic (GameController) separated from UI widgets
/// per the Constitution's Code Quality principle.
class GameFlow extends StatefulWidget {
  final ValueNotifier<SettingsModel> settingsNotifier;

  const GameFlow({super.key, required this.settingsNotifier});

  @override
  State<GameFlow> createState() => _GameFlowState();
}

class _GameFlowState extends State<GameFlow> {
  final DareRepository _dareRepository = DareRepository();
  final SensorService _sensorService = SensorService();
  final AvService _avService = AvService();
  final LocalSettingsRepository _settingsRepo = LocalSettingsRepository();
  late final GameSession _session;
  late final GameController _controller;

  bool _isLoading = true;
  bool _isInitialized = false;
  final GlobalKey<GameScreenState> _gameScreenKey =
      GlobalKey<GameScreenState>();

  // Current screen state
  _Screen _currentScreen = _Screen.home;

  // AV tempo tracking — how many ticks since last AV pulse
  int _ticksSinceLastPulse = 0;

  @override
  void initState() {
    super.initState();
    _session = GameSession();
    _controller = GameController(
      session: _session,
      dareRepository: _dareRepository,
      avService: _avService,
    );
    _controller.onExplode = _handleExplosion;
    _controller.onTick = _handleTick;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      _isInitialized = true;
      _initializeApp();
    }
  }

  Future<void> _initializeApp() async {
    // Set locale from EasyLocalization — safe here because
    // didChangeDependencies() runs after the context is fully available.
    final langCode = context.locale.languageCode;
    _dareRepository.setLanguage(langCode);
    await _dareRepository.loadIndex();
    await _avService.initialize();

    // Load persisted settings
    final loaded = await _settingsRepo.loadSettings();
    widget.settingsNotifier.value = loaded;

    setState(() => _isLoading = false);
  }

  /// Called when the user changes language in Settings.
  /// Reloads the index from the new locale subdirectory.
  Future<void> _handleLocaleChanged(Locale newLocale) async {
    context.setLocale(newLocale);
    _dareRepository.setLanguage(newLocale.languageCode);
    await _dareRepository.loadIndex();
    setState(() {});
  }

  /// Calculates the interval (in ticks of 100ms) between AV pulses.
  ///
  /// At progress 0.0 → ~every 20 ticks (2 seconds between pulses)
  /// At progress 1.0 → ~every 1 tick (100ms between pulses — rapid fire)
  int _pulseIntervalTicks(double progress) {
    // Exponential curve for dramatic acceleration
    final interval = (20 * (1.0 - progress * 0.95)).round();
    return interval.clamp(1, 20);
  }

  void _handleTick(double progress) {
    _ticksSinceLastPulse++;
    final interval = _pulseIntervalTicks(progress);

    if (_ticksSinceLastPulse >= interval) {
      _ticksSinceLastPulse = 0;

      // Trigger AV pulse
      _avService.playTick();
      _avService.vibrate(durationMs: 30 + (progress * 40).round());

      // Flash the screen red briefly
      _gameScreenKey.currentState?.flashRed(progress);
    }
  }

  void _handleStartGame() async {
    _ticksSinceLastPulse = 0;
    final settings = widget.settingsNotifier.value;

    // Apply sensitivity to sensor thresholds before starting
    _sensorService.updateThresholds(settings.sensitivity);

    // Lazy-load the selected pack, then set it active
    await _dareRepository.loadPackDares(settings.selectedThemeId);
    _dareRepository.setActiveTheme(settings.selectedThemeId);

    // Set the theme type for game rule enforcement (Rapid Fire lock)
    final themeType =
        _dareRepository.themeTypes[settings.selectedThemeId] ?? 'dare';
    _controller.setThemeType(themeType);

    await _controller.startGame(settings: settings);
    // Start monitoring motion sensors (US2)
    _sensorService.startListening((force, level) {
      if (level == SensorEventLevel.extreme) {
        _controller.detonateInstantly();
      } else {
        _controller.applyPenalty();
      }
    });
    setState(() => _currentScreen = _Screen.game);
  }

  void _handleSwipe() {
    _controller.advanceDare();
  }

  void _handleExplosion() {
    _sensorService.stopListening();
    setState(() => _currentScreen = _Screen.explosion);
  }

  void _handleRestart() {
    _sensorService.stopListening();
    _controller.resetGame();
    setState(() => _currentScreen = _Screen.home);
  }

  void _handlePlayAgain() {
    _sensorService.stopListening();
    _controller.resetGame();
    _handleStartGame();
  }

  void _handleSettingsChanged(SettingsModel updated) {
    widget.settingsNotifier.value = updated;
    _settingsRepo.saveSettings(updated);
  }

  @override
  void dispose() {
    _sensorService.stopListening();
    _avService.dispose();
    _controller.dispose();
    _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0D0D0D),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFFF4500)),
        ),
      );
    }

    return ValueListenableBuilder<SettingsModel>(
      valueListenable: widget.settingsNotifier,
      builder: (context, settings, _) {
        return switch (_currentScreen) {
          _Screen.home => HomeScreen(
            onStartGame: _handleStartGame,
            settings: settings,
            onSettingsChanged: _handleSettingsChanged,
            themeNames: _dareRepository.themeNames,
            themeTypes: _dareRepository.themeTypes,
            themeIcons: _dareRepository.themeIcons,
            themeColors: _dareRepository.themeColors,
            onLocaleChanged: _handleLocaleChanged,
          ),
          _Screen.game => GameScreen(
            key: _gameScreenKey,
            session: _session,
            onSwipe: _handleSwipe,
            onExploded: _handleExplosion,
            isCategory:
                (_dareRepository.themeTypes[widget
                        .settingsNotifier
                        .value
                        .selectedThemeId] ??
                    'dare') ==
                'category',
          ),
          _Screen.explosion => ExplosionScreen(
            onRestart: _handlePlayAgain,
            onGoHome: _handleRestart,
          ),
        };
      },
    );
  }
}

/// Simple enum to track which screen is active.
enum _Screen { home, game, explosion }
