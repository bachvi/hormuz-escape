import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';

import 'components.dart';
import 'game_data.dart';

final _rnd = Random();

/// Native Flame rewrite of Hormuz Escape. No WebView, no embedded HTML:
/// the loop, physics, collisions and rendering are all Dart/Flame.
class HormuzGame extends FlameGame with HasCollisionDetection, PanDetector {
  HormuzGame(this.hud);

  final HudState hud;

  late PlayerShip player;
  bool playing = false;
  bool shieldUp = false;
  double elapsed = 0;
  double scrollPx = 0;
  double distanceM = 0;
  double score = 0;
  double coinsRun = 0;
  int hull = 3;
  int stageIndex = 0;
  int combo = 0;
  double comboTimer = 0;
  int smoke = 1;
  // Prototype smoke: 2.6 s of cover after using SMOKE. While
  // smokeT > 0, drones veer off, patrols cannot lock on, and
  // missile / bomb detonations cannot hurt the player.
  double smokeT = 0;
  bool boosting = false;
  int nearRun = 0;
  double noHitDist = 0;
  double spawnTimer = 1.2;
  double pickupTimer = 5;
  double islandTimer = 8;
  double bannerTimer = 0;
  double hudTimer = 0;
  double flashTimer = 0;
  // Hit flashes last longer (2.5 s) than other flashes (1.6 s) and
  // cannot be overwritten by them, so 'HIT BY ...' is never lost
  // behind a near-miss / coin / mission message.
  double _flashDuration = 1.6;
  bool _hitFlashShowing = false;
  ShipDef ship = ships[1];

  @override
  Color backgroundColor() => const Color(0xFF0E4A6B);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
  }

  // ---- run lifecycle -------------------------------------------------------

  void startRun(int shipIndex) {
    ship = ships[shipIndex];
    hud.shipIndex = shipIndex;
    children.whereType<PositionComponent>().toList().forEach(
      (c) => c.removeFromParent(),
    );
    distanceM = 0;
    score = 0;
    coinsRun = 0;
    hull = ship.hull;
    stageIndex = 0;
    combo = 0;
    comboTimer = 0;
    smoke = 1;
    smokeT = 0;
    boosting = false;
    nearRun = 0;
    noHitDist = 0;
    shieldUp = ship.shield;
    spawnTimer = 1.0;
    pickupTimer = 4;
    islandTimer = 7;
    bannerTimer = 0;
    hud.missionsDone = [false, false, false];
    hud.missionProgress = [0, 0, 0];
    hud.flash = '';
    hud.lastHitCause = '';
    hud.lastHitDistance = 0;
    hud.sunkCause = '';
    hud.sunkDistance = 0;
    flashTimer = 0;
    _flashDuration = 1.6;
    _hitFlashShowing = false;
    hud.coins = hud.sessionCoins;
    hud.shieldUp = shieldUp;
    hud.banner = stages[0].name;
    bannerTimer = 2.5;
    player = PlayerShip(this, ship);
    player.position = Vector2(size.x / 2, size.y * 0.78);
    player.targetX = size.x / 2;
    add(player);
    playing = true;
    hud.setScreen('playing');
    resumeEngine();
    _syncHud();
  }

  void endRun(bool won) {
    playing = false;
    hud.runCoins = coinsRun.round();
    hud.won = won;
    hud.bestDistance = max(hud.bestDistance, distanceM.round());
    hud.sessionCoins += coinsRun.round();
    hud.coins = hud.sessionCoins;
    hud.setScreen('over');
    _syncHud();
  }

  void quitToMenu() {
    playing = false;
    children.whereType<PositionComponent>().toList().forEach(
      (c) => c.removeFromParent(),
    );
    hud.setScreen('menu');
    resumeEngine();
    _syncHud();
  }

  void pauseGame() {
    if (!playing) return;
    hud.setScreen('paused');
    pauseEngine();
  }

  void resumeGame() {
    hud.setScreen('playing');
    resumeEngine();
  }

  // ---- input ---------------------------------------------------------------

  @override
  void onPanStart(DragStartInfo info) {
    if (!playing) return;
    player.targetX = info.eventPosition.global.x;
  }

  @override
  void onPanUpdate(DragUpdateInfo info) {
    if (!playing) return;
    player.targetX = info.eventPosition.global.x;
  }

  @override
  void onPanEnd(DragEndInfo info) {
    if (!playing) return;
    // Finger lifted: stop where the ship is, do not keep sliding.
    player.targetX = player.position.x;
    player.vx = 0;
  }

  @override
  void onPanCancel() {
    if (!playing) return;
    player.targetX = player.position.x;
    player.vx = 0;
  }

  void setBoosting(bool value) => boosting = value && playing;

  void useSmoke() {
    if (!playing || smoke <= 0) return;
    smoke--;
    // Prototype doSmoke(): 2.6 s of cover, and any patrol lock
    // in progress is cleared (prototype resets expose to 0).
    // Drones are NOT exploded here — they veer off on their own
    // while smokeT > 0 (see DroneBoat.update).
    smokeT = 2.6;
    children.whereType<PatrolShip>().toList().forEach((p) => p.lock = 0);
    _setFlash('SMOKE — drones lost your trail!');
  }

  // One flash slot, shared by every message. Setting a flash resets
  // its timer (the old code never did, so a new message could vanish
  // almost instantly), and a hit flash cannot be overwritten by a
  // lesser message while it is showing.
  void _setFlash(String text, {bool isHit = false}) {
    if (_hitFlashShowing && !isHit) return;
    hud.flash = text;
    flashTimer = 0;
    _flashDuration = isHit ? 2.5 : 1.6;
    _hitFlashShowing = isHit;
    _syncHud();
  }

  // ---- events --------------------------------------------------------------

  void onPlayerHit(Vector2 at, String cause) {
    if (!playing || player.invulnerable > 0) return;
    hud.lastHitCause = cause;
    hud.lastHitDistance = distanceM.round();
    if (shieldUp) {
      shieldUp = false;
      hud.shieldUp = false;
      player.invulnerable = 2;
      _setFlash('SHIELD BLOCKED ${cause.toUpperCase()}!', isHit: true);
      return;
    }
    hull--;
    combo = 0;
    noHitDist = 0;
    player.invulnerable = 2;
    add(Explosion(this, at.clone(), 80));
    _setFlash('HIT BY ${cause.toUpperCase()}! -1 HULL', isHit: true);
    if (hull <= 0) {
      hud.sunkCause = cause;
      hud.sunkDistance = distanceM.round();
      add(Explosion(this, player.position.clone(), 130));
      player.removeFromParent();
      endRun(false);
      return;
    }
  }

  void onNearMiss() {
    if (!playing) return;
    nearRun++;
    combo++;
    comboTimer = 3;
    score += 25 * combo;
    _setFlash(combo > 1 ? 'CLOSE ONE! x$combo' : 'CLOSE ONE!');
    _checkMissions();
  }

  void onPickupContainer(ContainerPickup c) {
    final gain = (25 * ship.coinMult).round();
    coinsRun += gain;
    score += 50;
    _setFlash('+$gain COINS');
  }

  void onRescue(RescueBuoy b) {
    hud.rescues++;
    coinsRun += (20 * ship.coinMult).round();
    score += 100;
    // A rescued crew member also patches the hull: +1, up to
    // the ship's max. (The prototype had a separate 'repair'
    // pickup for this; the Flutter build dropped it, so rescue
    // now carries the heal — otherwise a lifebuoy that only
    // gives coins reads as useless while the ship is sinking.)
    if (hull < ship.hull) {
      hull++;
      _setFlash('CREW RESCUED! +1 HULL');
    } else {
      _setFlash('CREW RESCUED!');
    }
    _checkMissions();
  }

  void onPatrolLock() {
    hud.banner = 'LOCKED ON — MOVE!';
    bannerTimer = 1.6;
    _syncHud();
  }

  void _checkMissions() {
    hud.missionProgress = [
      noHitDist.round(),
      hud.rescues,
      nearRun,
    ];
    for (var i = 0; i < missionDefs.length; i++) {
      if (!hud.missionsDone[i] &&
          hud.missionProgress[i] >= missionDefs[i].target) {
        hud.missionsDone[i] = true;
        coinsRun += missionDefs[i].reward;
        _setFlash('MISSION COMPLETE! +${missionDefs[i].reward} COINS');
      }
    }
  }

  // ---- spawning ------------------------------------------------------------

  void _spawnHazard() {
    final w = size.x;
    final x = 50 + _rnd.nextDouble() * (w - 100);
    final roll = _rnd.nextDouble();
    switch (stageIndex) {
      case 0:
        _addMine(x);
        break;
      case 1:
        if (roll < 0.55) {
          _addMine(x);
        } else {
          add(DroneBoat(this, Vector2(x, -60)));
        }
        break;
      case 2:
        if (roll < 0.5) {
          _addMine(x);
        } else if (roll < 0.8) {
          add(DroneBoat(this, Vector2(x, -60)));
        } else {
          add(AircraftBomb(this, Vector2(x, size.y * 0.3)));
        }
        break;
      case 3:
        if (roll < 0.35) {
          _addMine(x);
        } else if (roll < 0.6) {
          add(DroneBoat(this, Vector2(x, -60)));
        } else if (roll < 0.8) {
          add(PatrolShip(this, Vector2(x, size.y * 0.2)));
        } else {
          add(AircraftBomb(this, Vector2(x, size.y * 0.3)));
        }
        break;
      case 4:
        if (roll < 0.3) {
          _addMine(x);
        } else if (roll < 0.55) {
          add(MissileZone(this, Vector2(x, size.y * 0.35)));
        } else if (roll < 0.75) {
          add(DroneBoat(this, Vector2(x, -60)));
        } else {
          add(AircraftBomb(this, Vector2(x, size.y * 0.3)));
        }
        break;
      case 5:
        if (roll < 0.4) {
          _addMine(x);
        } else if (roll < 0.65) {
          add(DroneBoat(this, Vector2(x, -60)));
        } else if (roll < 0.85) {
          add(MissileZone(this, Vector2(x, size.y * 0.35)));
        } else {
          add(PatrolShip(this, Vector2(x, size.y * 0.2)));
        }
        break;
      default:
        if (roll < 0.3) {
          _addMine(x);
        } else if (roll < 0.5) {
          add(DroneBoat(this, Vector2(x, -60)));
        } else if (roll < 0.7) {
          add(MissileZone(this, Vector2(x, size.y * 0.35)));
        } else if (roll < 0.85) {
          add(PatrolShip(this, Vector2(x, size.y * 0.2)));
        } else {
          add(AircraftBomb(this, Vector2(x, size.y * 0.3)));
        }
    }
  }

  void _addMine(double x) {
    add(Mine(this, Vector2(x, -50)));
    // Mines often travel in pairs at higher stages.
    if (stageIndex >= 2 && _rnd.nextDouble() < 0.4) {
      final x2 = (x + 90 + _rnd.nextDouble() * 60).clamp(40.0, size.x - 40);
      add(Mine(this, Vector2(x2, -110)));
    }
  }

  // ---- frame ---------------------------------------------------------------

  @override
  void update(double dt) {
    super.update(dt);
    elapsed += dt;
    if (hud.flash.isNotEmpty) {
      flashTimer += dt;
      if (flashTimer > _flashDuration) {
        hud.flash = '';
        flashTimer = 0;
        _hitFlashShowing = false;
      }
    }
    if (!playing) {
      scrollPx = 24;
      return;
    }
    final speed = 55 * ship.speedMult * (boosting ? 1.6 : 1.0);
    scrollPx = speed * 7;
    distanceM += speed * dt;
    score += speed * dt * 0.5;
    noHitDist += speed * dt;

    if (comboTimer > 0) {
      comboTimer -= dt;
      if (comboTimer <= 0) combo = 0;
    }
    if (smokeT > 0) {
      smokeT = (smokeT - dt).clamp(0, 2.6);
    }
    if (bannerTimer > 0) {
      bannerTimer -= dt;
      if (bannerTimer <= 0) hud.banner = '';
    }

    final newStage = (distanceM ~/ stageLength).clamp(0, 6);
    if (newStage != stageIndex) {
      stageIndex = newStage;
      hud.banner = stages[stageIndex].name;
      bannerTimer = 2.5;
    }

    spawnTimer -= dt;
    if (spawnTimer <= 0) {
      _spawnHazard();
      spawnTimer = (0.95 - stageIndex * 0.07).clamp(0.45, 0.95);
    }
    pickupTimer -= dt;
    if (pickupTimer <= 0) {
      pickupTimer = 5 + _rnd.nextDouble() * 4;
      final x = 50 + _rnd.nextDouble() * (size.x - 100);
      if (_rnd.nextDouble() < 0.6) {
        add(ContainerPickup(this, Vector2(x, -40)));
      } else {
        add(RescueBuoy(this, Vector2(x, -40)));
      }
    }
    islandTimer -= dt;
    if (islandTimer <= 0) {
      islandTimer = 9 + _rnd.nextDouble() * 6;
      final x = 70 + _rnd.nextDouble() * (size.x - 140);
      add(Island(this, Vector2(x, -90), 42 + _rnd.nextDouble() * 26));
    }

    _checkMissions();
    if (distanceM >= totalDistance) {
      endRun(true);
      return;
    }
    hudTimer += dt;
    if (hudTimer >= 0.15) {
      hudTimer = 0;
      _syncHud();
    }
  }

  void _syncHud() {
    hud.distance = distanceM.round();
    hud.score = score.round();
    hud.coins = hud.sessionCoins + coinsRun.round();
    hud.hull = hull;
    hud.maxHull = ship.hull;
    hud.stageIndex = stageIndex;
    hud.combo = combo;
    hud.smoke = smoke;
    hud.boosting = boosting;
    hud.shieldUp = shieldUp;
    hud.progress = (distanceM / totalDistance).clamp(0.0, 1.0);
    hud.nearRun = nearRun;
    hud.noHitDist = noHitDist.round();
    hud.missionProgress = [
      noHitDist.round(),
      hud.rescues,
      nearRun,
    ];
    hud.touch();
  }

  @override
  void render(Canvas canvas) {
    _drawSea(canvas);
    super.render(canvas);
    _drawWeather(canvas);
  }

  void _drawSea(Canvas canvas) {
    // Prototype drawSea(): vertical gradient #0e4a66 -> #0b3b54
    // (night storm: #07293e -> #0a3549), faint white wave strokes,
    // and yellow channel buoys at both edges.
    final top = stageIndex == 5
        ? const Color(0xFF07293E)
        : const Color(0xFF0E4A66);
    final bottom = stageIndex == 5
        ? const Color(0xFF0A3549)
        : const Color(0xFF0B3B54);
    final gradient = Gradient.linear(
      const Offset(0, 0),
      Offset(0, size.y),
      [top, bottom],
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      Paint()..shader = gradient,
    );
    // Wave strokes: 18 px arcs, every 64 px across, 46 px down,
    // white at 7% opacity, drifting with the scroll.
    final wave = Paint()
      ..color = const Color(0x12FFFFFF)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final off = (elapsed * scrollPx) % 46;
    final path = Path();
    for (var y = -46 + off; y < size.y + 46; y += 46) {
      for (var x = 14.0; x < size.x; x += 64) {
        final wob = sin((y + x) * 0.05 + elapsed) * 5;
        path.moveTo(x, y + wob);
        path.quadraticBezierTo(x + 9, y - 4 + wob, x + 18, y + wob);
      }
    }
    canvas.drawPath(path, wave);
    // Channel buoys: yellow dots at x=14 and x=W-14, every 128 px.
    final buoy = Paint()..color = const Color(0xD9F2A71B);
    final boff = (elapsed * scrollPx) % 128;
    for (var by = -128 + boff; by < size.y + 128; by += 128) {
      canvas.drawCircle(Offset(14, by), 3.5, buoy);
      canvas.drawCircle(Offset(size.x - 14, by + 64), 3.5, buoy);
    }
  }

  void _drawWeather(Canvas canvas) {
    if (stageIndex == 2) {
      // Fog Bank: darkness everywhere except a circle of visibility
      // around the player.
      final path = Path()
        ..addRect(Rect.fromLTWH(0, 0, size.x, size.y))
        ..addOval(
          Rect.fromCircle(center: player.position.toOffset(), radius: 150),
        )
        ..fillType = PathFillType.evenOdd;
      canvas.drawPath(path, Paint()..color = const Color(0xB00A2536));
    }
    if (stageIndex == 5) {
      // Night Storm: dark tint + rain streaks.
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.x, size.y),
        Paint()..color = const Color(0x40081018),
      );
      final rain = Paint()
        ..color = const Color(0x44FFFFFF)
        ..strokeWidth = 1.5;
      for (var i = 0; i < 24; i++) {
        final x = (i * 53 + elapsed * 40) % size.x;
        final y = (i * 89 + elapsed * 420) % size.y;
        canvas.drawLine(Offset(x, y), Offset(x - 8, y + 22), rain);
      }
    }
  }
}
