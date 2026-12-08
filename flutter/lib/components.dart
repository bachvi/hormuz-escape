import 'dart:math';
import 'package:flutter/widgets.dart';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import 'game_data.dart';
import 'hormuz_game.dart';

final _rnd = Random();

void drawShipHull(
  Canvas canvas,
  double w,
  double h,
  int hullColor,
  int deckColor, {
  bool containers = false,
  bool tanker = false,
}) {
  final hullPaint = Paint()..color = Color(hullColor);
  final deckPaint = Paint()..color = Color(deckColor);
  final outline = Paint()
    ..color = const Color(0xFFFFFFFF)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3;

  // Hull: pointed bow at the top, rounded stern.
  final path = Path()
    ..moveTo(0, -h / 2)
    ..lineTo(w / 2, -h * 0.28)
    ..lineTo(w / 2, h * 0.38)
    ..quadraticBezierTo(w / 2, h / 2, 0, h / 2)
    ..quadraticBezierTo(-w / 2, h / 2, -w / 2, h * 0.38)
    ..lineTo(-w / 2, -h * 0.28)
    ..close();
  canvas.drawPath(path, hullPaint);
  canvas.drawPath(path, outline);

  // Deck strip.
  final deck = Path()
    ..moveTo(0, -h * 0.30)
    ..lineTo(w * 0.38, -h * 0.14)
    ..lineTo(w * 0.38, h * 0.34)
    ..lineTo(-w * 0.38, h * 0.34)
    ..lineTo(-w * 0.38, -h * 0.14)
    ..close();
  canvas.drawPath(deck, deckPaint);

  if (containers) {
    const colors = [0xFFE74C3C, 0xFFF39C12, 0xFF27AE60, 0xFF2980B9];
    for (var i = 0; i < 4; i++) {
      final y = -h * 0.08 + i * h * 0.10;
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(0, y),
          width: w * 0.62,
          height: h * 0.075,
        ),
        Paint()..color = Color(colors[i % colors.length]),
      );
    }
  }
  if (tanker) {
    for (var i = 0; i < 3; i++) {
      final y = -h * 0.05 + i * h * 0.13;
      canvas.drawCircle(
        Offset(0, y),
        w * 0.26,
        Paint()..color = const Color(0xFFD5D8DC),
      );
      canvas.drawCircle(
        Offset(0, y),
        w * 0.26,
        Paint()
          ..color = const Color(0xFF0B1F33)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }
  // Bridge.
  canvas.drawRect(
    Rect.fromCenter(center: Offset(0, h * 0.40), width: w * 0.6, height: h * 0.06),
    Paint()..color = const Color(0xFF0B1F33),
  );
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
    // Wake — brighter so the ship reads against the sea.
    final wake = Paint()
      ..color = const Color(0xAAFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final wob = sin(wakeT * 6) * 3;
    canvas.drawPath(
      Path()
        ..moveTo(-size.x * 0.3, size.y * 0.52)
        ..quadraticBezierTo(-size.x * 0.5 + wob, size.y * 0.75, -size.x * 0.28, size.y * 0.95)
        ..moveTo(size.x * 0.3, size.y * 0.52)
        ..quadraticBezierTo(size.x * 0.5 - wob, size.y * 0.75, size.x * 0.28, size.y * 0.95),
      wake,
    );
    // Invulnerability blink fix (2026-12-08): the old code returned
    // early here, so the ship vanished completely half the time and
    // only its wake was visible. Now the ship is always drawn; while
    // invulnerable it gets a pulsing white ring instead.
    final blinking = invulnerable > 0 && (invulnerable * 10).floor() % 2 == 0;
    final isContainer = def.name == 'Container Ship';
    final isTanker = def.name == 'Oil Tanker';
    drawShipHull(
      canvas,
      size.x,
      size.y,
      def.hullColor,
      def.deckColor,
      containers: isContainer,
      tanker: isTanker,
    );
    if (blinking) {
      canvas.drawCircle(
        Offset.zero,
        size.y * 0.62,
        Paint()
          ..color = const Color(0xCCFFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
    if (game.shieldUp) {
      canvas.drawCircle(
        Offset.zero,
        size.y * 0.62,
        Paint()
          ..color = const Color(0x881ABC9C)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Mine) {
      game.onPlayerHit(other.position);
      other.removeFromParent();
    } else if (other is DroneBoat) {
      game.onPlayerHit(other.position);
      other.explode();
    } else if (other is Island) {
      game.onPlayerHit(other.position);
    } else if (other is PatrolShip) {
      game.onPlayerHit(other.position);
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
    final pulse = 0.5 + 0.5 * sin(t * 5 + phase);
    // Warning ring — yellow, so the mine reads as danger at a glance.
    canvas.drawCircle(
      Offset.zero,
      24 + pulse * 5,
      Paint()
        ..color = const Color(0xFFF1C40F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.drawCircle(
      Offset.zero,
      24 + pulse * 5,
      Paint()
        ..color = Color.fromRGBO(231, 76, 60, 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    // Spikes — 12, longer and tipped, not 8 short grey stubs.
    final spike = Paint()
      ..color = const Color(0xFF1A1A1A)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 12; i++) {
      final a = i * pi / 6;
      canvas.drawLine(
        Offset(cos(a) * 11, sin(a) * 11),
        Offset(cos(a) * 22, sin(a) * 22),
        spike,
      );
      canvas.drawCircle(
        Offset(cos(a) * 22, sin(a) * 22),
        2.5,
        Paint()..color = const Color(0xFFF1C40F),
      );
    }
    // Body — near-black with a top highlight, white outline.
    canvas.drawCircle(
      Offset.zero,
      15,
      Paint()..color = const Color(0xFF111111),
    );
    canvas.drawCircle(
      Offset(-4, -5),
      5,
      Paint()..color = const Color(0xFF5D6D7E),
    );
    canvas.drawCircle(
      Offset.zero,
      15,
      Paint()
        ..color = const Color(0xFFFFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    // Red core, pulsing.
    canvas.drawCircle(
      Offset(0, -2),
      5 + pulse * 1.5,
      Paint()..color = const Color(0xFFE74C3C),
    );
    canvas.drawCircle(
      Offset(0, -2),
      5 + pulse * 1.5,
      Paint()
        ..color = const Color(0xFFFFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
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
    // Chase the player sideways, move down faster than the scroll.
    final dx = game.player.position.x - position.x;
    position.x += dx.clamp(-170, 170) * dt;
    position.y += (game.scrollPx * 1.25) * dt;
    if (!nearMissCounted &&
        position.y > game.player.position.y + 20 &&
        (position.x - game.player.position.x).abs() < 110) {
      nearMissCounted = true;
      game.onNearMiss();
    }
    if (life <= 0) {
      // Self-destruct: hurts only if close.
      if ((position - game.player.position).length < 80) {
        game.onPlayerHit(position.clone());
      }
      explode();
      return;
    }
    if (position.y > game.size.y + 120) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    // Distinct drone boat (2026-12-08): no longer the generic player
    // hull. Low, flat, dark hull with a red stripe, a mast antenna
    // with a blinking red eye, and a camera dome at the bow.
    final hull = Path()
      ..moveTo(0, -size.y / 2)
      ..lineTo(size.x * 0.42, -size.y * 0.22)
      ..lineTo(size.x * 0.42, size.y * 0.32)
      ..quadraticBezierTo(size.x * 0.42, size.y / 2, 0, size.y / 2)
      ..quadraticBezierTo(-size.x * 0.42, size.y / 2, -size.x * 0.42, size.y * 0.32)
      ..lineTo(-size.x * 0.42, -size.y * 0.22)
      ..close();
    canvas.drawPath(hull, Paint()..color = const Color(0xFF1A252F));
    canvas.drawPath(
      hull,
      Paint()
        ..color = const Color(0xFFFFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    // Red stripe along the deck.
    canvas.drawRect(
      Rect.fromCenter(
          center: Offset(0, size.y * 0.05),
          width: size.x * 0.6,
          height: size.y * 0.12),
      Paint()..color = const Color(0xFFE74C3C),
    );
    // Camera dome at the bow.
    canvas.drawCircle(
      Offset(0, -size.y * 0.28),
      6,
      Paint()..color = const Color(0xFF3498DB),
    );
    canvas.drawCircle(
      Offset(0, -size.y * 0.28),
      6,
      Paint()
        ..color = const Color(0xFFFFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    // Mast antenna with a blinking red eye.
    canvas.drawLine(
      const Offset(0, 0),
      Offset(0, size.y * 0.32),
      Paint()
        ..color = const Color(0xFFECF0F1)
        ..strokeWidth = 2.5,
    );
    canvas.drawCircle(
      Offset(0, size.y * 0.36),
      4,
      Paint()..color = const Color(0xFFE74C3C),
    );
    // Wake.
    canvas.drawPath(
      Path()
        ..moveTo(-size.x * 0.25, size.y * 0.52)
        ..quadraticBezierTo(0, size.y * 0.68, size.x * 0.25, size.y * 0.52),
      Paint()
        ..color = const Color(0xAAFFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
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
      if ((position - game.player.position).length < 85) {
        game.onPlayerHit(position.clone());
      }
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final frac = (countdown / 2.0).clamp(0.0, 1.0);
    // Danger circle.
    canvas.drawCircle(
      Offset.zero,
      62,
      Paint()..color = const Color(0x55E74C3C),
    );
    canvas.drawCircle(
      Offset.zero,
      62,
      Paint()
        ..color = const Color(0xFFE74C3C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    // Shrinking ring = time left.
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: 62),
      -pi / 2,
      2 * pi * frac,
      false,
      Paint()
        ..color = const Color(0xFFFFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    final text = TextPaint(
      style: const TextStyle(
        color: Color(0xFFFFFFFF),
        fontSize: 28,
        fontWeight: FontWeight.bold,
      ),
    );
    text.render(
      canvas,
      countdown.ceil().toString(),
      Vector2(-10, -16),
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
    final coneX = position.x + sin(sweep * 0.9) * 90;
    final inCone = game.player.position.y > position.y &&
        game.player.position.y < position.y + 320 &&
        (game.player.position.x - coneX).abs() < 60;
    if (inCone) {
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
    // Searchlight cone.
    final coneX = sin(sweep * 0.9) * 90;
    final cone = Path()
      ..moveTo(0, size.y * 0.3)
      ..lineTo(coneX - 55, size.y * 0.3 + 320)
      ..lineTo(coneX + 55, size.y * 0.3 + 320)
      ..close();
    canvas.drawPath(
      cone,
      Paint()..color = Color.fromRGBO(253, 245, 180, lock > 0.3 ? 0.4 : 0.22),
    );
    drawShipHull(canvas, size.x, size.y, 0xFF5D6D7E, 0xFF95A5A6);
    // Distinct patrol ship (2026-12-08): bridge tower, radar mast
    // with a rotating bar, and a red hull stripe — not just a grey
    // copy of the player ship.
    canvas.drawRect(
      Rect.fromCenter(
          center: Offset(0, -size.y * 0.18),
          width: size.x * 0.55,
          height: size.y * 0.16),
      Paint()..color = const Color(0xFFECF0F1),
    );
    canvas.drawRect(
      Rect.fromCenter(
          center: Offset(0, -size.y * 0.18),
          width: size.x * 0.55,
          height: size.y * 0.16),
      Paint()
        ..color = const Color(0xFF0B1F33)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.drawLine(
      const Offset(0, -8),
      Offset(0, -size.y * 0.32),
      Paint()
        ..color = const Color(0xFFECF0F1)
        ..strokeWidth = 3,
    );
    final radarAngle = sweep * 1.5;
    canvas.drawLine(
      Offset(-cos(radarAngle) * 12, -size.y * 0.32),
      Offset(cos(radarAngle) * 12, -size.y * 0.32),
      Paint()
        ..color = const Color(0xFFE74C3C)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawRect(
      Rect.fromCenter(
          center: Offset(0, size.y * 0.22),
          width: size.x * 0.7,
          height: size.y * 0.05),
      Paint()..color = const Color(0xFFE74C3C),
    );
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
      if ((position - game.player.position).length < 80) {
        game.onPlayerHit(position.clone());
      }
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    // Shadow on the water, then a falling bomb dot.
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
    // Aircraft, top-down (2026-12-08): proper fuselage, swept wings,
    // tail fins and cockpit — not a tiny triangle. Dark grey with a
    // white outline so it reads against the sea.
    final body = Paint()..color = const Color(0xFF34495E);
    final edge = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final plane = Path()
      ..moveTo(0, -58)
      ..lineTo(7, -44)
      ..lineTo(34, -30)
      ..lineTo(34, -22)
      ..lineTo(8, -28)
      ..lineTo(6, -8)
      ..lineTo(16, 6)
      ..lineTo(16, 12)
      ..lineTo(5, 8)
      ..lineTo(4, 26)
      ..lineTo(0, 30)
      ..lineTo(-4, 26)
      ..lineTo(-5, 8)
      ..lineTo(-16, 12)
      ..lineTo(-16, 6)
      ..lineTo(-6, -8)
      ..lineTo(-8, -28)
      ..lineTo(-34, -22)
      ..lineTo(-34, -30)
      ..lineTo(-7, -44)
      ..close();
    canvas.drawPath(plane, body);
    canvas.drawPath(plane, edge);
    canvas.drawCircle(
      const Offset(0, -44),
      4,
      Paint()..color = const Color(0xFF5DADE2),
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
    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()..color = const Color(0xFF6E7B4A),
    );
    canvas.drawCircle(
      Offset.zero,
      radius * 0.75,
      Paint()..color = const Color(0xFF8A9A5B),
    );
    canvas.drawCircle(
      Offset(-radius * 0.3, -radius * 0.2),
      radius * 0.18,
      Paint()..color = const Color(0xFF2E7D32),
    );
    canvas.drawCircle(
      Offset(radius * 0.3, radius * 0.25),
      radius * 0.14,
      Paint()..color = const Color(0xFF2E7D32),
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
    final bob = sin(t * 3) * 2;
    canvas.save();
    canvas.translate(0, bob);
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: 30, height: 30),
      Paint()..color = const Color(0xFFF39C12),
    );
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: 30, height: 30),
      Paint()
        ..color = const Color(0xFF0B1F33)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawLine(const Offset(-15, 0), const Offset(15, 0),
        Paint()..color = const Color(0xFF0B1F33)..strokeWidth = 2);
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
    final bob = sin(t * 3) * 2;
    canvas.save();
    canvas.translate(0, bob);
    canvas.drawCircle(
      Offset.zero,
      16,
      Paint()..color = const Color(0xFFFF6F00),
    );
    canvas.drawCircle(
      Offset.zero,
      8,
      Paint()..color = const Color(0xFF062A4A),
    );
    canvas.drawCircle(
      Offset.zero,
      16,
      Paint()
        ..color = const Color(0xFFFFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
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
