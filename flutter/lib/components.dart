import 'dart:math';
import 'package:flutter/widgets.dart';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import 'game_data.dart';
import 'hormuz_game.dart';

final _rnd = Random();

// Prototype-matched drawing (2026-12-08): all sprites below are copied
// from the web prototype's draw functions in
// workspace/your_files/hormuz-escape/hormuz-escape.html
// (drawSea / drawIsland / drawMine / drawDrone / drawPatrol /
// drawStrike / drawPickup / drawShip), same colours and shapes.
// The prototype uses rounded-rectangle hulls, not pointed bows.

RRect _rr(double x, double y, double w, double h, double r) =>
    RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));

void _fillRRect(Canvas canvas, double x, double y, double w, double h,
    double r, int color) {
  canvas.drawRRect(_rr(x, y, w, h, r), Paint()..color = Color(color));
}

/// Player ship, exactly as in the prototype's drawShip(): a rounded
/// rectangle hull, with a different deck per ship type.
void drawPlayerShip(Canvas canvas, double w, double h, ShipDef def) {
  // Hull.
  switch (def.name) {
    case 'Fishing Boat':
      _fillRRect(canvas, -w / 2, -h / 2, w, h, 10, 0xFF159A8C);
      _fillRRect(canvas, -w / 2 + 3, -h / 2 + 8, w - 6, 15, 5, 0xFFF2F4F4);
      _fillRRect(canvas, -w / 2 + 4, 2, w - 8, h / 2 - 8, 5, 0xFF0E6E64);
      break;
    case 'Container Ship':
      _fillRRect(canvas, -w / 2, -h / 2, w, h, 9, 0xFFB3402F);
      const cols = [0xFF2E7FC2, 0xFFE8A13F, 0xFF3FAE6A, 0xFF7A5FC0];
      for (var rI = 0; rI < 3; rI++) {
        for (var cI = 0; cI < 2; cI++) {
          _fillRRect(
            canvas,
            -w / 2 + 3.5 + cI * (w / 2 - 2),
            -h / 2 + 6 + rI * 15,
            w / 2 - 5.5,
            12.5,
            2,
            cols[(rI * 2 + cI) % 4],
          );
        }
      }
      _fillRRect(canvas, -w / 2 + 4, h / 2 - 19, w - 8, 13, 3, 0xFFEEF2F3);
      _fillRRect(canvas, -w / 2 + 7, h / 2 - 16.5, 6, 6, 1.5, 0xFF394650);
      break;
    case 'Oil Tanker':
      _fillRRect(canvas, -w / 2, -h / 2, w, h, 10, 0xFF333D45);
      _fillRRect(canvas, -w / 2 + 4, -h / 2 + 8, w - 8, h - 30, 7, 0xFFC95F1E);
      canvas.drawLine(
        Offset(0, -h / 2 + 10),
        Offset(0, h / 2 - 24),
        Paint()
          ..color = const Color(0x4D000000)
          ..strokeWidth = 2.4,
      );
      _fillRRect(canvas, -w / 2 + 5, h / 2 - 20, w - 10, 13, 3, 0xFFEEF2F3);
      break;
    default: // LNG Carrier
      _fillRRect(canvas, -w / 2, -h / 2, w, h, 10, 0xFF7D8B95);
      for (final double cy in <double>[-h / 2 + 17, 4, h / 2 - 26]) {
        canvas.drawCircle(Offset(0, cy), 10.5, Paint()..color = const Color(0xFFEEF2F3));
      }
      _fillRRect(canvas, -w / 2 + 5, h / 2 - 15, w - 10, 10, 3, 0xFF394650);
      break;
  }
}

class PlayerShip extends PositionComponent with CollisionCallbacks {
  PlayerShip(this.game, this.def) {
    size = Vector2(def.width, def.height);
    anchor = Anchor.center;
    add(RectangleHitbox(
      size: Vector2(def.width * 0.8, def.height * 0.9),
      position: Vector2(def.width * 0.1, def.height * 0.05),
    ));
  }

  final HormuzGame game;
  final ShipDef def;
  double vx = 0;
  double targetX = 0;
  double invulnerable = 0;
  double wakeT = 0;

  @override
  void update(double dt) {
    super.update(dt);
    if (invulnerable > 0) invulnerable -= dt;
    // Steering fix (2026-12-08): the old model accumulated velocity
    // (vx += ...) with no damping, so the ship kept sliding after the
    // finger lifted and oscillated left/right across the screen.
    // Now velocity is a direct function of the distance to the finger:
    // it shrinks to zero as the ship arrives, so it can never overshoot
    // and drift on its own. Releasing the finger stops the ship.
    final dx = targetX - position.x;
    if (dx.abs() < 6) {
      vx = 0;
      position.x = targetX;
    } else {
      final maxVx = 260 * def.turnMult;
      vx = (dx * 10).clamp(-maxVx, maxVx);
      position.x += vx * dt;
    }
    final half = size.x / 2 + 4;
    if (position.x < half) {
      position.x = half;
      vx = 0;
    }
    if (position.x > game.size.x - half) {
      position.x = game.size.x - half;
      vx = 0;
    }
    // Night-storm drift (stage 6 only, index 5) — reduced so the new
    // steering can always counter it.
    if (game.stageIndex == 5) {
      position.x += sin(game.elapsed * 1.4) * 16 * dt;
    }
    wakeT += dt;
  }

  @override
  void render(Canvas canvas) {
    // Wake, as in the prototype: a white triangle under the ship.
    final wakePaint = Paint()..color = const Color(0x33FFFFFF);
    canvas.drawPath(
      Path()
        ..moveTo(-size.x * 0.42, size.y * 0.4)
        ..lineTo(0, size.y * 0.95)
        ..lineTo(size.x * 0.42, size.y * 0.4)
        ..close(),
      wakePaint,
    );
    // Invulnerability, as in the prototype: 45% opacity while blinking,
    // never invisible.
    final blinking = invulnerable > 0 && (invulnerable * 10).floor() % 2 == 0;
    if (blinking) {
      canvas.saveLayer(
        null,
        Paint()..color = const Color(0x73FFFFFF),
      );
    }
    drawPlayerShip(canvas, size.x, size.y, def);
    if (blinking) canvas.restore();
    // Prototype drawShip(): while smokeT > 0, 7 grey puffs trail
    // below the ship, growing as they fall away.
    if (game.smokeT > 0) {
      final puff = Paint()..color = const Color(0x80DCE4E8);
      for (var i = 0; i < 7; i++) {
        canvas.drawCircle(
          Offset(sin(i * 2.4 + game.elapsed * 2) * 22, 16 + i * 13),
          15 + i * 4.5,
          puff,
        );
      }
    }
    if (game.shieldUp) {
      canvas.drawCircle(
        Offset.zero,
        size.y * 0.62,
        Paint()
          ..color = const Color(0xE68CD2FF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
    }
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Mine) {
      game.onPlayerHit(other.position, 'a mine');
      other.removeFromParent();
    } else if (other is DroneBoat) {
      // Prototype: a drone touching the ship in smoke bursts
      // without hurting it (damage only if smokeT <= 0).
      if (game.smokeT > 0) {
        other.explode();
      } else {
        game.onPlayerHit(other.position, 'a drone boat');
        other.explode();
      }
    } else if (other is Island) {
      game.onPlayerHit(other.position, 'an island');
    } else if (other is PatrolShip) {
      game.onPlayerHit(other.position, 'a patrol ship');
    } else if (other is ContainerPickup) {
      game.onPickupContainer(other);
      other.removeFromParent();
    } else if (other is RescueBuoy) {
      game.onRescue(other);
      other.removeFromParent();
    }
  }
}

class Mine extends PositionComponent with CollisionCallbacks {
  Mine(this.game, Vector2 pos) {
    position = pos;
    size = Vector2(44, 44);
    anchor = Anchor.center;
    add(CircleHitbox(radius: 16, position: Vector2(6, 6)));
    phase = _rnd.nextDouble() * 6;
  }

  final HormuzGame game;
  late final double phase;
  double t = 0;
  bool nearMissCounted = false;
  double sway = 0;

  @override
  void update(double dt) {
    super.update(dt);
    t += dt;
    position.y += game.scrollPx * dt;
    sway = sin(t * 1.2 + phase) * 18 * dt;
    position.x += sway;
    if (!nearMissCounted &&
        position.y > game.player.position.y + 20 &&
        (position.x - game.player.position.x).abs() < 110) {
      nearMissCounted = true;
      game.onNearMiss();
    }
    if (position.y > game.size.y + 120) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    // Prototype drawMine(): blinking red ring, 8 spike rectangles,
    // dark body, grey highlight, pulsing red core. No yellow ring,
    // no yellow spike tips, no white outline.
    final blink = 0.5 + 0.5 * sin(t * 6 + phase);
    const r = 13.0;
    canvas.drawCircle(
      Offset.zero,
      r + 7 + blink * 3,
      Paint()
        ..color = Color.fromRGBO(232, 72, 63, 0.25 + 0.45 * blink)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.save();
    for (var i = 0; i < 8; i++) {
      final a = i / 8 * pi * 2;
      canvas.save();
      canvas.rotate(a);
      canvas.drawRRect(
        _rr(8, -2.4, 9, 4.8, 2),
        Paint()..color = const Color(0xFF2C3540),
      );
      canvas.restore();
    }
    canvas.drawCircle(Offset.zero, r, Paint()..color = const Color(0xFF2C3540));
    canvas.drawCircle(
      const Offset(-3.5, -3.5),
      5.5,
      Paint()..color = const Color(0xFF46545F),
    );
    canvas.drawCircle(
      Offset.zero,
      3.4 + blink * 1.2,
      Paint()..color = const Color(0xFFE8483F),
    );
    canvas.restore();
  }
}

class DroneBoat extends PositionComponent with CollisionCallbacks {
  DroneBoat(this.game, Vector2 pos) {
    position = pos;
    size = Vector2(40, 56);
    anchor = Anchor.center;
    add(RectangleHitbox(size: Vector2(34, 48), position: Vector2(3, 4)));
    life = 5;
  }

  final HormuzGame game;
  late double life;
  bool dead = false;
  bool nearMissCounted = false;

  void explode() {
    if (dead) return;
    dead = true;
    game.add(Explosion(game, position.clone(), 70));
    removeFromParent();
  }

  @override
  void update(double dt) {
    super.update(dt);
    life -= dt;
    if (game.smokeT > 0) {
      // Prototype: while smokeT > 0 drones veer away from the
      // centre of the screen and drift up instead of chasing.
      final away = position.x < game.size.x / 2 ? -1.0 : 1.0;
      position.x += away * 160 * dt;
      // ...and drift down much slower than usual while veering off.
      position.y += (game.scrollPx * 0.5) * dt;
    } else {
      // Chase the player sideways, move down faster than the scroll.
      final dx = game.player.position.x - position.x;
      position.x += dx.clamp(-170, 170) * dt;
      position.y += (game.scrollPx * 1.25) * dt;
    }
    if (!nearMissCounted &&
        position.y > game.player.position.y + 20 &&
        (position.x - game.player.position.x).abs() < 110) {
      nearMissCounted = true;
      game.onNearMiss();
    }
    if (life <= 0) {
      // Self-destruct: hurts only if close, and never in smoke.
      if (game.smokeT <= 0 &&
          (position - game.player.position).length < 80) {
        game.onPlayerHit(position.clone(), 'a drone boat');
      }
      explode();
      return;
    }
    if (position.y > game.size.y + 120) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    // Prototype drawDrone(): wake triangle, dark hull, red top strip,
    // yellow dot. No antenna, no camera dome, no white outline.
    // Scale: prototype drone is 16x32; this component is 40x56, so
    // the shapes below are drawn at 2x the prototype coordinates.
    canvas.drawPath(
      Path()
        ..moveTo(-14, 32)
        ..lineTo(0, 60)
        ..lineTo(14, 32)
        ..close(),
      Paint()..color = const Color(0x40FFFFFF),
    );
    _fillRRect(canvas, -16, -32, 32, 64, 14, 0xFF37424E);
    _fillRRect(canvas, -16, -32, 32, 18, 8, 0xFFE8483F);
    canvas.drawCircle(
      const Offset(0, -8),
      6.8,
      Paint()..color = const Color(0xFFFFD166),
    );
    if (life < 1.2) {
      canvas.drawCircle(
        Offset.zero,
        8,
        Paint()
          ..color = Color.fromRGBO(
            232,
            72,
            63,
            0.5 + 0.5 * sin(game.elapsed * 16),
          ),
      );
    }
  }
}

class MissileZone extends PositionComponent {
  MissileZone(this.game, Vector2 pos) {
    position = pos;
    size = Vector2(150, 150);
    anchor = Anchor.center;
    countdown = 2.0;
  }

  final HormuzGame game;
  late double countdown;
  double t = 0;
  bool detonated = false;

  @override
  void update(double dt) {
    super.update(dt);
    t += dt;
    countdown -= dt;
    position.y += game.scrollPx * 0.7 * dt;
    if (countdown <= 0 && !detonated) {
      detonated = true;
      game.add(Explosion(game, position.clone(), 90));
      // Prototype: a strike detonating in smoke cannot hurt you.
      if (game.smokeT <= 0 &&
          (position - game.player.position).length < 85) {
        game.onPlayerHit(position.clone(), 'a missile');
      }
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    // Prototype drawStrike(): translucent red fill, red ring that
    // shrinks as the timer runs out, centre dot, crosshair ticks,
    // and the timer (1 decimal) above the circle — not a big number
    // inside it.
    final p = 1 - countdown / 2.0;
    const r = 62.0;
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..color = Color.fromRGBO(
          232,
          72,
          63,
          0.14 + 0.12 * sin(t * 14),
        ),
    );
    canvas.drawCircle(
      Offset.zero,
      r * (0.4 + 0.6 * p),
      Paint()
        ..color = const Color(0xFFE8483F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    canvas.drawCircle(
      Offset.zero,
      5,
      Paint()..color = const Color(0xFFE8483F),
    );
    final tick = Paint()
      ..color = const Color(0xCCE8483F)
      ..strokeWidth = 2;
    canvas.drawLine(Offset(-r - 6, 0), Offset(-r + 8, 0), tick);
    canvas.drawLine(Offset(r - 8, 0), Offset(r + 6, 0), tick);
    canvas.drawLine(Offset(0, -r - 6), Offset(0, -r + 8), tick);
    canvas.drawLine(Offset(0, r - 8), Offset(0, r + 6), tick);
    final text = TextPaint(
      style: const TextStyle(
        color: Color(0xFFFFFFFF),
        fontSize: 13,
        fontWeight: FontWeight.w800,
      ),
    );
    text.render(
      canvas,
      countdown.toStringAsFixed(1),
      Vector2(-8, -r - 24),
    );
  }
}

class PatrolShip extends PositionComponent with CollisionCallbacks {
  PatrolShip(this.game, Vector2 pos) {
    position = pos;
    size = Vector2(56, 120);
    anchor = Anchor.center;
    add(RectangleHitbox(size: Vector2(48, 108), position: Vector2(4, 6)));
    dir = _rnd.nextBool() ? 1 : -1;
    sweep = _rnd.nextDouble() * 6;
  }

  final HormuzGame game;
  late int dir;
  late double sweep;
  double lock = 0;
  double t = 0;
  bool nearMissCounted = false;

  @override
  void update(double dt) {
    super.update(dt);
    t += dt;
    sweep += dt;
    position.x += dir * 55 * dt;
    if (position.x < 50 || position.x > game.size.x - 50) dir = -dir;
    position.y += game.scrollPx * 0.55 * dt;
    // Searchlight cone sweeps; lock on while the player is inside it.
    // Prototype: while smokeT > 0 the lock never builds (and using
    // SMOKE clears any lock already in progress).
    final coneX = position.x + sin(sweep * 0.9) * 90;
    final inCone = game.player.position.y > position.y &&
        game.player.position.y < position.y + 320 &&
        (game.player.position.x - coneX).abs() < 60;
    if (game.smokeT > 0) {
      lock = 0;
    } else if (inCone) {
      lock += dt;
      if (lock >= 2.0) {
        lock = 0;
        game.onPatrolLock();
        game.add(
          MissileZone(game, game.player.position.clone()),
        );
      }
    } else {
      lock = (lock - dt * 1.5).clamp(0, 2);
    }
    if (!nearMissCounted &&
        position.y > game.player.position.y + 20 &&
        (position.x - game.player.position.x).abs() < 130) {
      nearMissCounted = true;
      game.onNearMiss();
    }
    if (position.y > game.size.y + 160) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    // Prototype drawPatrol(): a gradient spotlight cone (arc radius
    // 235, +/-0.42 rad) sweeping in front of the ship, and the hull
    // drawn across — grey hull, dark inner deck, light top, yellow dot.
    // No bridge tower, radar bar or red stripe: those were invented
    // in the earlier Flutter redraw.
    final la = pi / 2 + sin(sweep) * 0.95;
    canvas.save();
    canvas.rotate(la);
    final cone = Path()
      ..moveTo(0, 0)
      ..addArc(Rect.fromCircle(center: Offset.zero, radius: 235), -0.42, 0.84)
      ..close();
    canvas.drawPath(
      cone,
      Paint()..color = const Color(0x57FFF0AA),
    );
    canvas.restore();
    // Hull across: rotate 90 degrees in the direction of travel.
    canvas.save();
    canvas.rotate(dir > 0 ? pi / 2 : -pi / 2);
    _fillRRect(canvas, -26, -68, 52, 136, 18, 0xFF546672);
    _fillRRect(canvas, -18, -24, 36, 44, 8, 0xFF394650);
    _fillRRect(canvas, -10, -60, 20, 24, 6, 0xFF8FA3AE);
    canvas.drawCircle(
      const Offset(0, 8),
      8,
      Paint()..color = const Color(0xFFFFD166),
    );
    canvas.restore();
    if (lock > 0.3) {
      final text = TextPaint(
        style: const TextStyle(
          color: Color(0xFFFF5252),
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      );
      text.render(canvas, 'LOCK ${lock.toStringAsFixed(1)}s', Vector2(-30, -size.y * 0.7));
    }
  }
}

class AircraftBomb extends PositionComponent {
  AircraftBomb(this.game, Vector2 pos) {
    position = pos;
    size = Vector2(120, 120);
    anchor = Anchor.center;
    timer = 1.2;
    target = pos.clone();
  }

  final HormuzGame game;
  late double timer;
  late final Vector2 target;
  double t = 0;
  bool detonated = false;

  @override
  void update(double dt) {
    super.update(dt);
    t += dt;
    timer -= dt;
    position.y += game.scrollPx * 0.7 * dt;
    if (timer <= 0 && !detonated) {
      detonated = true;
      game.add(Explosion(game, position.clone(), 80));
      // Prototype: a bomb detonating in smoke cannot hurt you.
      if (game.smokeT <= 0 &&
          (position - game.player.position).length < 80) {
        game.onPlayerHit(position.clone(), 'an aircraft bomb');
      }
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    // Prototype has no visible aircraft sprite at all: only the
    // aircraft's shadow moving across the water, which then drops a
    // bomb (drawn as a strike circle). So this no longer draws the
    // invented top-down plane — just the shadow oval and the falling
    // bomb dot, as in the prototype.
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 70, height: 26),
      Paint()..color = const Color(0x66000000),
    );
    final frac = (1.2 - timer) / 1.2;
    canvas.drawCircle(
      Offset(0, -30 * frac),
      5 + frac * 4,
      Paint()..color = const Color(0xFF2C3E50),
    );
  }
}

class Island extends PositionComponent with CollisionCallbacks {
  Island(this.game, Vector2 pos, double r) {
    position = pos;
    size = Vector2(r * 2, r * 2);
    anchor = Anchor.center;
    radius = r;
    add(CircleHitbox(radius: r * 0.8, position: Vector2(r * 0.2, r * 0.2)));
  }

  final HormuzGame game;
  late final double radius;

  @override
  void update(double dt) {
    super.update(dt);
    position.y += game.scrollPx * dt;
    if (position.y - radius > game.size.y + 80) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    // Prototype drawIsland(): tan sand ring, green island, three
    // dark-green tree blobs.
    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()..color = const Color(0xFFC9A86A),
    );
    canvas.drawCircle(
      Offset.zero,
      radius * 0.78,
      Paint()..color = const Color(0xFF5E9E52),
    );
    canvas.drawCircle(
      Offset(-radius * 0.3, -radius * 0.15),
      radius * 0.2,
      Paint()..color = const Color(0xFF3F7D38),
    );
    canvas.drawCircle(
      Offset(radius * 0.28, radius * 0.2),
      radius * 0.24,
      Paint()..color = const Color(0xFF3F7D38),
    );
    canvas.drawCircle(
      Offset(radius * 0.05, -radius * 0.35),
      radius * 0.15,
      Paint()..color = const Color(0xFF3F7D38),
    );
  }
}

class ContainerPickup extends PositionComponent with CollisionCallbacks {
  ContainerPickup(this.game, Vector2 pos) {
    position = pos;
    size = Vector2(36, 36);
    anchor = Anchor.center;
    add(CircleHitbox(radius: 16, position: Vector2(2, 2)));
  }

  final HormuzGame game;
  double t = 0;

  @override
  void update(double dt) {
    super.update(dt);
    t += dt;
    position.y += game.scrollPx * dt;
    if (position.y > game.size.y + 80) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    // Prototype drawPickup() container: orange box 28x20, two black
    // vertical lines, and a gold coin in the middle.
    final bob = sin(t * 3) * 2.5;
    canvas.save();
    canvas.translate(0, bob);
    _fillRRect(canvas, -14, -10, 28, 20, 3, 0xFFE8843F);
    final line = Paint()
      ..color = const Color(0x40000000)
      ..strokeWidth = 2;
    canvas.drawLine(const Offset(-5, -10), const Offset(-5, 10), line);
    canvas.drawLine(const Offset(5, -10), const Offset(5, 10), line);
    canvas.drawCircle(
      Offset.zero,
      5,
      Paint()..color = const Color(0xFFFFD166),
    );
    canvas.drawCircle(
      Offset.zero,
      5,
      Paint()
        ..color = const Color(0xFFB7791F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.restore();
  }
}

class RescueBuoy extends PositionComponent with CollisionCallbacks {
  RescueBuoy(this.game, Vector2 pos) {
    position = pos;
    size = Vector2(40, 40);
    anchor = Anchor.center;
    add(CircleHitbox(radius: 17, position: Vector2(3, 3)));
  }

  final HormuzGame game;
  double t = 0;

  @override
  void update(double dt) {
    super.update(dt);
    t += dt;
    position.y += game.scrollPx * dt;
    if (position.y > game.size.y + 80) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    // Prototype drawPickup() rescue: white lifebuoy ring with two
    // red arcs, and a small person (skin-coloured dot) in the middle.
    final bob = sin(t * 3) * 2.5;
    canvas.save();
    canvas.translate(0, bob);
    canvas.drawCircle(
      Offset.zero,
      11,
      Paint()
        ..color = const Color(0xFFF4F6F7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );
    final red = Paint()
      ..color = const Color(0xFFE8483F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: 11),
        pi * 0.15, pi * 0.45, false, red);
    canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: 11),
        pi * 1.15, pi * 0.45, false, red);
    canvas.drawCircle(
      const Offset(0, -2),
      3.6,
      Paint()..color = const Color(0xFFFFD9A0),
    );
    canvas.restore();
  }
}

class Explosion extends PositionComponent {
  Explosion(this.game, Vector2 pos, double r) {
    position = pos;
    size = Vector2(r * 2, r * 2);
    anchor = Anchor.center;
    radius = r;
    life = 0.5;
  }

  final HormuzGame game;
  late final double radius;
  late double life;

  @override
  void update(double dt) {
    super.update(dt);
    life -= dt;
    position.y += game.scrollPx * 0.5 * dt;
    if (life <= 0) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final frac = (life / 0.5).clamp(0.0, 1.0);
    canvas.drawCircle(
      Offset.zero,
      radius * (1.2 - frac * 0.4),
      Paint()..color = Color.fromRGBO(255, 140, 0, 0.75 * frac + 0.2),
    );
    canvas.drawCircle(
      Offset.zero,
      radius * 0.6 * (1.1 - frac * 0.3),
      Paint()..color = Color.fromRGBO(255, 220, 80, 0.85 * frac + 0.15),
    );
  }
}
