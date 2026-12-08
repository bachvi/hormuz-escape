import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'game_data.dart';
import 'hormuz_game.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const HormuzApp());
}

class HormuzApp extends StatefulWidget {
  const HormuzApp({super.key});

  @override
  State<HormuzApp> createState() => _HormuzAppState();
}

class _HormuzAppState extends State<HormuzApp> {
  late final HudState hud;
  late final HormuzGame game;

  @override
  void initState() {
    super.initState();
    hud = HudState();
    game = HormuzGame(hud);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hormuz Escape',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF062A4A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF1ABC9C),
          secondary: Color(0xFFF39C12),
        ),
      ),
      home: Scaffold(
        body: ListenableBuilder(
          listenable: hud,
          builder: (context, _) {
            return Stack(
              fit: StackFit.expand,
              children: [
                GameWidget(game: game),
                if (hud.screen == 'playing') _buildHud(),
                if (hud.screen == 'playing' && hud.banner.isNotEmpty)
                  _buildBanner(),
                if (hud.screen == 'playing' && hud.flash.isNotEmpty)
                  _buildFlash(),
                if (hud.screen == 'menu') _buildMenu(),
                if (hud.screen == 'paused') _buildPause(),
                if (hud.screen == 'over') _buildGameOver(),
              ],
            );
          },
        ),
      ),
    );
  }

  // ---- HUD -----------------------------------------------------------------

  Widget _buildHud() {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                _hearts(),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stages[hud.stageIndex].name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 3),
                      LinearProgressIndicator(
                        value: hud.progress,
                        backgroundColor: Colors.white24,
                        color: const Color(0xFF1ABC9C),
                        minHeight: 5,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${hud.distance} m',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: game.pauseGame,
                  icon: const Icon(Icons.pause),
                  tooltip: 'Pause',
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Text(
                  'SCORE ${hud.score}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 14),
                const Icon(
                  Icons.monetization_on,
                  size: 16,
                  color: Color(0xFFF39C12),
                ),
                Text(' ${hud.coins}'),
                const Spacer(),
                if (hud.combo > 1)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE74C3C),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'COMBO x${hud.combo}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                if (hud.shieldUp) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.shield, size: 18, color: Color(0xFF1ABC9C)),
                ],
              ],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _holdButton(
                  label: 'SMOKE (${hud.smoke})',
                  icon: Icons.cloud,
                  enabled: hud.smoke > 0,
                  onTap: game.useSmoke,
                ),
                _holdButton(
                  label: 'BOOST',
                  icon: Icons.rocket_launch,
                  enabled: true,
                  active: hud.boosting,
                  onDown: () => game.setBoosting(true),
                  onUp: () => game.setBoosting(false),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _hearts() {
    return Row(
      children: List.generate(
        hud.maxHull,
        (i) => Icon(
          i < hud.hull ? Icons.favorite : Icons.favorite_border,
          color: const Color(0xFFE74C3C),
          size: 18,
        ),
      ),
    );
  }

  Widget _holdButton({
    required String label,
    required IconData icon,
    required bool enabled,
    bool active = false,
    VoidCallback? onTap,
    VoidCallback? onDown,
    VoidCallback? onUp,
  }) {
    final child = Opacity(
      opacity: enabled ? 1 : 0.4,
      child: Container(
        width: 96,
        height: 64,
        decoration: BoxDecoration(
          color: active ? const Color(0xFF1ABC9C) : const Color(0xAA0B1F33),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white38),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: Colors.white),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
    if (onDown != null) {
      return Listener(
        onPointerDown: (_) => onDown(),
        onPointerUp: (_) => onUp?.call(),
        onPointerCancel: (_) => onUp?.call(),
        child: child,
      );
    }
    return GestureDetector(onTap: enabled ? onTap : null, child: child);
  }

  Widget _buildBanner() {
    return Positioned(
      top: 110,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black54,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            hud.banner,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFlash() {
    return Positioned(
      top: 165,
      left: 0,
      right: 0,
      child: Center(
        child: Text(
          hud.flash,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFFF39C12),
            shadows: [Shadow(blurRadius: 6, color: Colors.black)],
          ),
        ),
      ),
    );
  }

  // ---- Menu ----------------------------------------------------------------

  Widget _buildMenu() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xCC062A4A), Color(0xFF062A4A)],
        ),
      ),
      child: SafeArea(
        // SET SAIL is pinned to the bottom, outside the scroll
        // area: on a phone the ship list + missions are taller
        // than one screen, so the button used to sit below the
        // fold with no visible cue to scroll down to it.
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 4),
                    const Text(
                      'HORMUZ\nESCAPE',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w900,
                        height: 1.0,
                        letterSpacing: 2,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'A neutral merchant ship. One strait.\nNo flags, no sides — just survive.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.white70),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'CHOOSE YOUR SHIP',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...List.generate(ships.length, (i) {
                      final s = ships[i];
                      final selected = hud.shipIndex == i;
                      return GestureDetector(
                        onTap: () => setState(() => hud.shipIndex = i),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(
                                    0xFF1ABC9C,
                                  ).withValues(alpha: 0.25)
                                : Colors.white10,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selected
                                  ? const Color(0xFF1ABC9C)
                                  : Colors.white24,
                              width: selected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 64,
                                decoration: BoxDecoration(
                                  color: Color(s.hullColor),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                ),
                                // Ship icon: white on the prototype hull
                                // colours (all dark/mid), so it reads clearly.
                                child: const Icon(
                                  Icons.directions_boat,
                                  size: 26,
                                  color: Color(0xFFFFFFFF),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Text(
                                      s.tagline,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.white70,
                                      ),
                                    ),
                                    Text(
                                      'Hull ${s.hull}  •  Speed x${s.speedMult}  •  Coins x${s.coinMult}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (selected)
                                const Icon(
                                  Icons.check_circle,
                                  color: Color(0xFF1ABC9C),
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                    const Text(
                      'MISSIONS (THIS SESSION)',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...List.generate(missionDefs.length, (i) {
                      final m = missionDefs[i];
                      final done = hud.missionsDone[i];
                      final prog = hud.missionProgress[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Icon(
                              done
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color: done
                                  ? const Color(0xFF1ABC9C)
                                  : Colors.white54,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${m.title}  ($prog/${m.target})  •  +${m.reward} coins',
                                style: TextStyle(
                                  decoration: done
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: done ? Colors.white54 : Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 6),
                    Text(
                      'Note: in this first build, missions track this session. '
                      'True daily missions (saved by local date, reset at 00:00) '
                      'are the planned follow-up.',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.white54,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'HOW TO PLAY\n'
                      '• Drag left / right to steer. Your ship has inertia.\n'
                      '• Hold BOOST to speed up — harder to dodge.\n'
                      '• SMOKE hides you for 2.6 s: drones break off, patrols can’t lock on, and missile / bomb blasts can’t hurt you.\n'
                      '• Lifebuoys rescue crew and repair +1 hull.\n'
                      '• Every hazard warns you first. Watch the red zones.',
                      style: TextStyle(fontSize: 13, color: Colors.white70),
                    ),
                    if (hud.bestDistance > 0) ...[
                      const SizedBox(height: 10),
                      Text(
                        'Best distance: ${hud.bestDistance} m of 4,200 m',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                    const SizedBox(height: 8),
                    const Text(
                      'Neutral waters: no country is shown as friend or foe.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11, color: Colors.white54),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: ElevatedButton(
                onPressed: () => game.startRun(hud.shipIndex),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1ABC9C),
                  // Same bug as PLAY AGAIN (2026-12-08): the button text
                  // colour was left to the theme and rendered blank on
                  // this device. Force white, on the button and the text.
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                child: const Text(
                  'SET SAIL',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---- Pause / Game over ---------------------------------------------------

  Widget _buildPause() {
    return _overlayPanel(
      title: 'PAUSED',
      children: [
        _missionList(),
        const SizedBox(height: 16),
        _menuButton('RESUME', game.resumeGame),
        const SizedBox(height: 8),
        _menuButton('RESTART', () => game.startRun(hud.shipIndex)),
        const SizedBox(height: 8),
        _menuButton('QUIT TO MENU', game.quitToMenu, secondary: true),
      ],
    );
  }

  Widget _buildGameOver() {
    final pct = (hud.distance / totalDistance * 100).round().clamp(0, 100);
    final remaining = (totalDistance - hud.distance).round().clamp(0, 4200);
    return _overlayPanel(
      title: hud.won ? 'YOU MADE IT THROUGH!' : 'SHIP SUNK',
      children: [
        Text(
          hud.won
              ? 'You crossed the whole strait. The cargo is safe.'
              : 'You sailed $pct% of the strait — $remaining m short of the way out.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70),
        ),
        if (!hud.won && hud.sunkCause.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            'Sunk by ${hud.sunkCause} at ${hud.sunkDistance} m.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFFFF8A7A),
            ),
          ),
        ],
        const SizedBox(height: 14),
        _statRow('Distance', '${hud.distance} m'),
        _statRow('Progress', '$pct%'),
        _statRow('Score', '${hud.score}'),
        _statRow('Coins earned', '+${hud.runCoins}'),
        _statRow(
          'Missions',
          '${hud.missionsDone.where((d) => d).length} / 3 complete',
        ),
        const SizedBox(height: 16),
        _menuButton('PLAY AGAIN', () => game.startRun(hud.shipIndex)),
        const SizedBox(height: 8),
        _menuButton('MENU', game.quitToMenu, secondary: true),
      ],
    );
  }

  Widget _overlayPanel({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF0B1F33),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 12),
              ...children,
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuButton(
    String label,
    VoidCallback onPressed, {
    bool secondary = false,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: secondary ? Colors.white24 : const Color(0xFF1ABC9C),
        // Text colour was left to the theme and PLAY AGAIN rendered
        // blank on the teal button in the 2026-12-08 screenshots.
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        textStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
      child: Text(label, style: const TextStyle(color: Colors.white)),
    );
  }

  Widget _statRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _missionList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(missionDefs.length, (i) {
        final m = missionDefs[i];
        final done = hud.missionsDone[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            '${done ? '✓' : '○'} ${m.title} (${hud.missionProgress[i]}/${m.target})',
            style: TextStyle(
              color: done ? const Color(0xFF1ABC9C) : Colors.white,
            ),
          ),
        );
      }),
    );
  }
}
