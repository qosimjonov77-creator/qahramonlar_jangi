import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../logic/app_controller.dart';
import '../models/game_enums.dart';
import 'battle_screen.dart';
import 'hero_select_screen.dart';
import 'hub_screen.dart';
import 'login_screen.dart';
import 'splash_screen.dart';

/// Ekranlarni almashtiradi va klaviatura boshqaruvini ushlaydi.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final FocusNode _focus = FocusNode();
  AppScreen? _lastScreen;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  static final _digitKeys = <LogicalKeyboardKey, AbilityType>{
    LogicalKeyboardKey.digit1: AbilityType.attack,
    LogicalKeyboardKey.numpad1: AbilityType.attack,
    LogicalKeyboardKey.digit2: AbilityType.strong,
    LogicalKeyboardKey.numpad2: AbilityType.strong,
    LogicalKeyboardKey.digit3: AbilityType.shield,
    LogicalKeyboardKey.numpad3: AbilityType.shield,
    LogicalKeyboardKey.digit4: AbilityType.heal,
    LogicalKeyboardKey.numpad4: AbilityType.heal,
  };

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final app = context.read<AppController>();
    final k = event.logicalKey;
    final enter = k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.numpadEnter;
    final esc = k == LogicalKeyboardKey.escape;

    switch (app.screen) {
      case AppScreen.hub:
        if (enter) {
          app.goHeroSelect();
          return KeyEventResult.handled;
        }
      case AppScreen.heroSelect:
        if (k == LogicalKeyboardKey.arrowLeft) {
          app.cycleHero(-1);
          return KeyEventResult.handled;
        }
        if (k == LogicalKeyboardKey.arrowRight) {
          app.cycleHero(1);
          return KeyEventResult.handled;
        }
        if (enter) {
          app.startBattle();
          return KeyEventResult.handled;
        }
        if (esc) {
          app.goHub();
          return KeyEventResult.handled;
        }
      case AppScreen.battle:
        final b = app.battle;
        if (b == null) return KeyEventResult.ignored;
        if (b.showResult) {
          if (enter) {
            app.rematch();
            return KeyEventResult.handled;
          }
          if (esc) {
            app.goHub();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        }
        if (b.paused && enter) {
          b.togglePause();
          return KeyEventResult.handled;
        }
        if (esc) {
          b.togglePause();
          return KeyEventResult.handled;
        }
        final ability = _digitKeys[k];
        if (ability != null) {
          b.playerAct(ability);
          return KeyEventResult.handled;
        }
      case AppScreen.splash:
      case AppScreen.login:
        break;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();

    // Kirish ekranidan chiqqach klaviatura fokusini qaytarib olamiz
    if (_lastScreen != app.screen) {
      _lastScreen = app.screen;
      if (app.screen != AppScreen.login) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _focus.requestFocus();
        });
      }
    }

    final Widget screen = switch (app.screen) {
      AppScreen.splash => const SplashScreen(key: ValueKey('splash')),
      AppScreen.login => const LoginScreen(key: ValueKey('login')),
      AppScreen.hub => const HubScreen(key: ValueKey('hub')),
      AppScreen.heroSelect => const HeroSelectScreen(key: ValueKey('select')),
      AppScreen.battle => BattleScreen(key: ValueKey('battle-${app.battleId}')),
    };

    return Focus(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: _onKey,
      child: Listener(
        onPointerDown: (_) {
          if (app.screen != AppScreen.login) _focus.requestFocus();
        },
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: screen,
        ),
      ),
    );
  }
}