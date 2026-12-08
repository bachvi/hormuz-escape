import 'package:flutter/foundation.dart';

/// All user-facing strings are English. The game is neutral: no country
/// names, no flags, no real-world news or events.

class ShipDef {
  const ShipDef({
    required this.name,
    required this.tagline,
    required this.speedMult,
    required this.turnMult,
    required this.hull,
    required this.coinMult,
    required this.width,
    required this.height,
    required this.hullColor,
    required this.deckColor,
    this.shield = false,
  });

  final String name;
  final String tagline;
  final double speedMult;
  final double turnMult;
  final int hull;
  final double coinMult;
  final double width;
  final double height;
  final int hullColor;
  final int deckColor;
  final bool shield;
}

const List<ShipDef> ships = [
  ShipDef(
    name: 'Fishing Boat',
    tagline: 'Fast and nimble. Small hull, quick turns.',
    speedMult: 1.15,
    turnMult: 1.35,
    hull: 3,
    coinMult: 1.0,
    width: 39,
    height: 71,
    hullColor: 0xFF159A8C,
    deckColor: 0xFFF2E6C9,
  ),
  ShipDef(
    name: 'Container Ship',
    tagline: 'Balanced. The all-rounder of the fleet.',
    speedMult: 1.0,
    turnMult: 1.0,
    hull: 3,
    coinMult: 1.0,
    width: 48,
    height: 98,
    hullColor: 0xFFB3402F,
    deckColor: 0xFF2F6F9F,
  ),
  ShipDef(
    name: 'Oil Tanker',
    tagline: 'Slow and tough. 5 hull, earns 2x coins.',
    speedMult: 0.85,
    turnMult: 0.8,
    hull: 5,
    coinMult: 2.0,
    width: 57,
    height: 126,
    hullColor: 0xFF333D45,
    deckColor: 0xFFC0392B,
  ),
  ShipDef(
    name: 'LNG Carrier',
    tagline: 'Balanced, with a shield that blocks one hit.',
    speedMult: 1.0,
    turnMult: 1.0,
    hull: 3,
    coinMult: 1.0,
    width: 48,
    height: 99,
    hullColor: 0xFF7D8B95,
    deckColor: 0xFF1ABC9C,
    shield: true,
  ),
];

class StageDef {
  const StageDef(this.name, this.subtitle);
  final String name;
  final String subtitle;
}

const List<StageDef> stages = [
  StageDef('Stage 1 — The Gateway', 'Drifting mines only. Learn to steer.'),
  StageDef('Stage 2 — Narrow Channel', 'Drone boats join the hunt.'),
  StageDef('Stage 3 — Fog Bank', 'Low visibility. Trust your radar.'),
  StageDef('Stage 4 — Searchlight Zone', 'Patrol ships sweep the water.'),
  StageDef('Stage 5 — Missile Corridor', 'Warning zones. Move out in time.'),
  StageDef('Stage 6 — Night Storm', 'Heavy seas push your ship around.'),
  StageDef('Stage 7 — The Way Out', 'Everything at once. Short and sharp.'),
];

const double totalDistance = 4200;
const double stageLength = 600;

class MissionDef {
  const MissionDef(this.id, this.title, this.detail, this.target, this.reward);
  final String id;
  final String title;
  final String detail;
  final int target;
  final int reward;
}

const List<MissionDef> missionDefs = [
  MissionDef(
    'no-hit',
    'Sail 1,500 m in one run without a single hit',
    'One clean run. No bumps, no scrapes.',
    1500,
    50,
  ),
  MissionDef(
    'rescue',
    'Rescue 2 crew members',
    'Pick up lifebuoys. Counts across this session.',
    2,
    75,
  ),
  MissionDef(
    'near-miss',
    'Score 10 near-misses in one run',
    'Slip past hazards at close range.',
    10,
    100,
  ),
];

/// Shared mutable state between the Flame game and the Flutter UI.
/// The game writes; the UI listens.
class HudState extends ChangeNotifier {
  String screen = 'menu'; // menu | playing | paused | over
  int shipIndex = 1;
  int distance = 0;
  int score = 0;
  int coins = 0;
  int sessionCoins = 0;
  int runCoins = 0;
  int hull = 3;
  int maxHull = 3;
  int stageIndex = 0;
  int combo = 0;
  int smoke = 1;
  bool boosting = false;
  bool shieldUp = false;
  double progress = 0; // 0..1 of the whole 4,200 m
  String banner = '';
  String flash = ''; // one-shot near-miss / hit text
  // Last hit, so the player (and the game-over screen) can say why
  // the ship was hit — and, on the fatal hit, why it sank.
  String lastHitCause = ''; // e.g. 'a mine'
  int lastHitDistance = 0;
  String sunkCause = ''; // e.g. 'a mine', set on the fatal hit
  int sunkDistance = 0;
  bool won = false;
  int bestDistance = 0;
  int nearRun = 0;
  int noHitDist = 0;
  int rescues = 0;
  List<bool> missionsDone = [false, false, false];
  List<int> missionProgress = [0, 0, 0];

  void setScreen(String s) {
    if (screen != s) {
      screen = s;
      notifyListeners();
    }
  }

  void touch() => notifyListeners();
}
