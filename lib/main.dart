import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const RuneOfTimeApp());

const Color _ink = Color(0xFF090B16);
const Color _panel = Color(0xE8151A2B);
const Color _gold = Color(0xFFFFD166);
const Color _cyan = Color(0xFF63E6E2);

class RuneOfTimeApp extends StatelessWidget {
  const RuneOfTimeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RUNAS DO TEMPO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: _ink,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8D68FF),
          brightness: Brightness.dark,
        ),
      ),
      home: const MainMenu(),
    );
  }
}

enum Difficulty { easy, medium, hard }

extension DifficultyLabel on Difficulty {
  String get label => switch (this) {
        Difficulty.easy => 'FÁCIL',
        Difficulty.medium => 'MÉDIA',
        Difficulty.hard => 'DIFÍCIL',
      };

  String get detail => switch (this) {
        Difficulty.easy => 'Mais vida, mais mana e mais chances de encontrar magias raras.',
        Difficulty.medium => 'A experiência equilibrada, como os antigos jogos cobravam.',
        Difficulty.hard => 'Inimigos brutais, recursos escassos e relíquias raras.',
      };
}

class SpellDef {
  const SpellDef({
    required this.id,
    required this.name,
    required this.tier,
    required this.cost,
    required this.damage,
    required this.symbol,
    required this.color,
    required this.description,
  });

  final String id;
  final String name;
  final int tier;
  final double cost;
  final double damage;
  final String symbol;
  final Color color;
  final String description;
}

const Map<String, SpellDef> spellBook = {
  'fire': SpellDef(id: 'fire', name: 'FOGO', tier: 1, cost: 12, damage: 28, symbol: '✦', color: Color(0xFFFF6B35), description: 'Projétil incandescente que causa queimadura.'),
  'water': SpellDef(id: 'water', name: 'ÁGUA', tier: 1, cost: 10, damage: 16, symbol: '◇', color: Color(0xFF54C7EC), description: 'Jato arcano que desacelera o alvo.'),
  'earth': SpellDef(id: 'earth', name: 'TERRA', tier: 1, cost: 14, damage: 25, symbol: '⬟', color: Color(0xFFB68A56), description: 'Estilhaços minerais que atordoam.'),
  'air': SpellDef(id: 'air', name: 'AR', tier: 1, cost: 9, damage: 13, symbol: '≈', color: Color(0xFFB7E4F9), description: 'Lâmina de vento que empurra inimigos.'),
  'magma': SpellDef(id: 'magma', name: 'MAGMA', tier: 2, cost: 24, damage: 56, symbol: '♨', color: Color(0xFFFF4D24), description: 'Explosão de lava com dano em área.'),
  'ice': SpellDef(id: 'ice', name: 'GELO', tier: 2, cost: 22, damage: 34, symbol: '❄', color: Color(0xFF8CEBFF), description: 'Congela o inimigo por alguns segundos.'),
  'quake': SpellDef(id: 'quake', name: 'TERREMOTO', tier: 2, cost: 28, damage: 48, symbol: '⌁', color: Color(0xFFC49A65), description: 'Abalo sísmico que atinge todos por perto.'),
  'lightning': SpellDef(id: 'lightning', name: 'RELÂMPAGO', tier: 2, cost: 26, damage: 72, symbol: 'ϟ', color: Color(0xFFFFF078), description: 'Raio veloz que salta para outro alvo.'),
  'darkness': SpellDef(id: 'darkness', name: 'ESCURIDÃO', tier: 3, cost: 34, damage: 54, symbol: '◉', color: Color(0xFFAA82E8), description: 'Energia sombria que também restaura vida.'),
  'light': SpellDef(id: 'light', name: 'LUZ', tier: 3, cost: 32, damage: 44, symbol: '☼', color: Color(0xFFFFE9A6), description: 'Explosão sagrada que cura o conjurador.'),
  'summon': SpellDef(id: 'summon', name: 'INVOCAÇÃO', tier: 3, cost: 42, damage: 0, symbol: '♜', color: Color(0xFF8EF0B2), description: 'Invoca um guardião aliado temporário.'),
  'tech': SpellDef(id: 'tech', name: 'TECNOLOGIA', tier: 3, cost: 38, damage: 48, symbol: '⌘', color: Color(0xFF64E3D0), description: 'Hackeia e desativa criaturas mecânicas e mágicas.'),
  'time': SpellDef(id: 'time', name: 'TEMPO', tier: 4, cost: 100, damage: 190, symbol: '⧖', color: Color(0xFFFFD166), description: 'A magia proibida: congela o mundo e apaga quase tudo do campo de batalha.'),
};

class EnemySpawn {
  const EnemySpawn(this.x, this.y, this.kind);
  final double x;
  final double y;
  final String kind;
}

class PickupSpawn {
  const PickupSpawn(this.x, this.y, this.spellId);
  final double x;
  final double y;
  final String spellId;
}

class LevelDef {
  const LevelDef({
    required this.name,
    required this.subtitle,
    required this.rows,
    required this.enemies,
    required this.pickups,
    required this.theme,
    this.boss = false,
  });

  final String name;
  final String subtitle;
  final List<String> rows;
  final List<EnemySpawn> enemies;
  final List<PickupSpawn> pickups;
  final Color theme;
  final bool boss;
}

const List<LevelDef> levels = [
  LevelDef(
    name: 'CRIPTA DAS CINZAS',
    subtitle: 'O despertar das quatro forças',
    theme: Color(0xFF8F604C),
    rows: [
      '###############',
      '#.............#',
      '#..##.........#',
      '#.............#',
      '#......#......#',
      '#......#......#',
      '#.............#',
      '#..#..........#',
      '#..#..........#',
      '#.............#',
      '#...........E.#',
      '#.............#',
      '###############',
    ],
    enemies: [
      EnemySpawn(8.5, 2.5, 'imp'),
      EnemySpawn(11.5, 4.5, 'imp'),
      EnemySpawn(5.5, 8.5, 'crawler'),
      EnemySpawn(10.5, 9.5, 'archer'),
    ],
    pickups: [
      PickupSpawn(4.5, 1.5, 'water'),
      PickupSpawn(2.5, 6.5, 'earth'),
      PickupSpawn(8.5, 10.5, 'air'),
    ],
  ),
  LevelDef(
    name: 'FORJA ABISSAL',
    subtitle: 'A pedra aprende a queimar',
    theme: Color(0xFFB44C36),
    rows: [
      '###############',
      '#.............#',
      '#...#....##...#',
      '#...#.........#',
      '#.............#',
      '#.###...###...#',
      '#.............#',
      '#...##........#',
      '#........##...#',
      '#.............#',
      '#..#........E.#',
      '#.............#',
      '###############',
    ],
    enemies: [
      EnemySpawn(10.5, 1.5, 'golem'),
      EnemySpawn(7.5, 4.5, 'imp'),
      EnemySpawn(12.5, 6.5, 'archer'),
      EnemySpawn(4.5, 9.5, 'shade'),
      EnemySpawn(9.5, 10.5, 'crawler'),
      EnemySpawn(2.5, 4.5, 'golem'),
    ],
    pickups: [
      PickupSpawn(2.5, 1.5, 'magma'),
      PickupSpawn(6.5, 6.5, 'ice'),
      PickupSpawn(12.5, 9.5, 'quake'),
      PickupSpawn(1.5, 10.5, 'lightning'),
    ],
  ),
  LevelDef(
    name: 'OBSERVATÓRIO DO FIM',
    subtitle: 'O guardião que devora eras',
    theme: Color(0xFF6654A6),
    boss: true,
    rows: [
      '###############',
      '#.............#',
      '#..##.....##..#',
      '#.............#',
      '#.....#.......#',
      '#.....#.......#',
      '#.............#',
      '#.##......##..#',
      '#.............#',
      '#......#......#',
      '#...........E.#',
      '#.............#',
      '###############',
    ],
    enemies: [
      EnemySpawn(8.5, 2.5, 'shade'),
      EnemySpawn(3.5, 4.5, 'tech'),
      EnemySpawn(11.5, 4.5, 'golem'),
      EnemySpawn(4.5, 9.5, 'archer'),
      EnemySpawn(10.5, 9.5, 'tech'),
      EnemySpawn(7.5, 7.5, 'overlord'),
    ],
    pickups: [
      PickupSpawn(2.5, 1.5, 'darkness'),
      PickupSpawn(12.5, 1.5, 'light'),
      PickupSpawn(1.5, 6.5, 'summon'),
      PickupSpawn(13.5, 7.5, 'tech'),
    ],
  ),
];

class Enemy {
  Enemy({required this.x, required this.y, required this.kind, required this.hp, required this.maxHp, required this.speed, required this.damage, required this.range});
  double x;
  double y;
  final String kind;
  double hp;
  final double maxHp;
  final double speed;
  final double damage;
  final double range;
  double attackTimer = 0;
  double burnTimer = 0;
  double slowTimer = 0;
  double freezeTimer = 0;
  double stunTimer = 0;
  double disableTimer = 0;
  double flashTimer = 0;
  double get size => kind == 'overlord' ? 1.65 : (kind == 'golem' ? 1.25 : 0.9);
}

class RunePickup {
  RunePickup(this.x, this.y, this.spellId);
  final double x;
  final double y;
  final String spellId;
}

class GameState extends ChangeNotifier {
  final math.Random _random = math.Random();
  final Set<LogicalKeyboardKey> keys = {};
  Difficulty difficulty = Difficulty.medium;
  int levelIndex = 0;
  double playerX = 1.8;
  double playerY = 1.8;
  double direction = 0;
  double health = 100;
  double mana = 100;
  double cooldown = 0;
  double castFlash = 0;
  double invulnerable = 0;
  double allyTimer = 0;
  double allyAttack = 0;
  double messageTimer = 0;
  String message = 'Encontre as runas e abra caminho.';
  bool paused = false;
  bool gameOver = false;
  bool won = false;
  bool godMode = false;
  bool revealMap = false;
  bool timeUnlocked = false;
  bool showControls = true;
  String? lastCast;
  int kills = 0;
  String? selectedId = 'fire';
  late List<String> grid;
  final List<Enemy> enemies = [];
  final List<RunePickup> pickups = [];
  final Set<String> unlocked = {'fire'};

  SpellDef get selectedSpell => spellBook[selectedId] ?? spellBook['fire']!;
  int get currentLevel => levelIndex + 1;
  bool get isLastLevel => levelIndex == levels.length - 1;
  bool get exitOpen => enemies.isEmpty;
  bool get isAlive => !gameOver && !won;

  void start(Difficulty selectedDifficulty) {
    difficulty = selectedDifficulty;
    levelIndex = 0;
    health = difficulty == Difficulty.easy ? 125 : 100;
    mana = difficulty == Difficulty.easy ? 100 : (difficulty == Difficulty.hard ? 65 : 85);
    direction = 0;
    kills = 0;
    godMode = false;
    revealMap = false;
    timeUnlocked = false;
    unlocked
      ..clear()
      ..addAll({'fire'});
    selectedId = 'fire';
    gameOver = false;
    won = false;
    paused = false;
    loadLevel();
    notifyListeners();
  }

  void loadLevel() {
    final level = levels[levelIndex];
    grid = level.rows;
    playerX = 1.8;
    playerY = 1.8;
    direction = 0;
    cooldown = 0;
    castFlash = 0;
    enemies.clear();
    pickups.clear();
    for (final spawn in level.enemies) {
      final stats = _enemyStats(spawn.kind);
      final scale = difficulty == Difficulty.easy ? 0.78 : (difficulty == Difficulty.hard ? 1.45 : 1.0);
      enemies.add(Enemy(
        x: spawn.x,
        y: spawn.y,
        kind: spawn.kind,
        hp: stats.$1 * scale,
        maxHp: stats.$1 * scale,
        speed: stats.$2 * (difficulty == Difficulty.hard ? 1.18 : 1.0),
        damage: stats.$3 * (difficulty == Difficulty.easy ? 0.7 : (difficulty == Difficulty.hard ? 1.45 : 1.0)),
        range: stats.$4,
      ));
    }
    for (final spawn in level.pickups) {
      pickups.add(RunePickup(spawn.x, spawn.y, spawn.spellId));
    }
    // Relíquias extras: a chance cai bastante no modo difícil.
    final dropChance = difficulty == Difficulty.easy ? 0.62 : (difficulty == Difficulty.medium ? 0.34 : 0.14);
    if (_random.nextDouble() < dropChance) {
      final available = levelIndex == 0
          ? ['water', 'earth', 'air']
          : (levelIndex == 1 ? ['magma', 'ice', 'quake', 'lightning'] : ['darkness', 'light', 'summon', 'tech']);
      final cell = _findOpenCell();
      if (cell != null) pickups.add(RunePickup(cell.$1 + 0.5, cell.$2 + 0.5, available[_random.nextInt(available.length)]));
    }
    message = levelIndex == 2 ? 'O guardião espera no centro do observatório.' : 'Elimine os inimigos. A saída está selada.';
    messageTimer = 4;
  }

  (double, double, double, double) _enemyStats(String kind) => switch (kind) {
        'crawler' => (36, 1.45, 7, 1.1),
        'imp' => (48, 1.05, 9, 1.25),
        'archer' => (42, 0.75, 8, 6.5),
        'golem' => (110, 0.52, 17, 1.55),
        'shade' => (70, 1.25, 13, 1.3),
        'tech' => (85, 0.82, 12, 5.5),
        'overlord' => (520, 0.58, 22, 7),
        _ => (40, 1, 8, 1),
      };

  (int, int)? _findOpenCell() {
    for (var i = 0; i < 70; i++) {
      final x = 1 + _random.nextInt(grid.first.length - 2);
      final y = 1 + _random.nextInt(grid.length - 2);
      if (!_isWall(x + 0.5, y + 0.5) && (x + 0.5 - playerX).abs() + (y + 0.5 - playerY).abs() > 4) return (x, y);
    }
    return null;
  }

  bool _isWall(double x, double y) {
    final cx = x.floor();
    final cy = y.floor();
    if (cy < 0 || cy >= grid.length || cx < 0 || cx >= grid[cy].length) return true;
    return grid[cy][cx] == '#';
  }

  bool _hasLineOfSight(double x1, double y1, double x2, double y2) {
    final distance = math.sqrt(math.pow(x2 - x1, 2) + math.pow(y2 - y1, 2));
    final steps = (distance * 8).ceil();
    for (var i = 1; i < steps; i++) {
      final t = i / steps;
      if (_isWall(x1 + (x2 - x1) * t, y1 + (y2 - y1) * t)) return false;
    }
    return true;
  }

  void setKey(LogicalKeyboardKey key, bool pressed) {
    if (pressed) {
      keys.add(key);
    } else {
      keys.remove(key);
    }
  }

  void update(double dt) {
    if (paused || gameOver || won) return;
    dt = dt.clamp(0.0, 0.05).toDouble();
    if (cooldown > 0) cooldown -= dt;
    if (castFlash > 0) castFlash -= dt;
    if (invulnerable > 0) invulnerable -= dt;
    if (messageTimer > 0) messageTimer -= dt;
    if (allyTimer > 0) allyTimer -= dt;
    mana = math.min(100.0, mana + (difficulty == Difficulty.easy ? 7.0 : 5.0) * dt).toDouble();

    final turn = (keys.contains(LogicalKeyboardKey.arrowRight) || keys.contains(LogicalKeyboardKey.keyE) ? 1.0 : 0.0) -
        (keys.contains(LogicalKeyboardKey.arrowLeft) || keys.contains(LogicalKeyboardKey.keyQ) ? 1.0 : 0.0);
    direction = _wrapAngle(direction + turn * 2.25 * dt);

    var forward = (keys.contains(LogicalKeyboardKey.keyW) || keys.contains(LogicalKeyboardKey.arrowUp) ? 1.0 : 0.0) -
        (keys.contains(LogicalKeyboardKey.keyS) || keys.contains(LogicalKeyboardKey.arrowDown) ? 1.0 : 0.0);
    var strafe = (keys.contains(LogicalKeyboardKey.keyD) ? 1.0 : 0.0) - (keys.contains(LogicalKeyboardKey.keyA) ? 1.0 : 0.0);
    final movingLength = math.sqrt(forward * forward + strafe * strafe);
    if (movingLength > 0) {
      forward /= movingLength;
      strafe /= movingLength;
      final speed = 2.7 * dt;
      final dx = (math.cos(direction) * forward - math.sin(direction) * strafe) * speed;
      final dy = (math.sin(direction) * forward + math.cos(direction) * strafe) * speed;
      if (!_isWall(playerX + dx + dx.sign * 0.18, playerY)) playerX += dx;
      if (!_isWall(playerX, playerY + dy + dy.sign * 0.18)) playerY += dy;
    }

    for (final enemy in enemies.toList()) {
      if (enemy.hp <= 0) continue;
      enemy.attackTimer -= dt;
      enemy.flashTimer = math.max(0.0, enemy.flashTimer - dt).toDouble();
      if (enemy.burnTimer > 0) {
        enemy.burnTimer -= dt;
        enemy.hp -= 8 * dt;
      }
      if (enemy.slowTimer > 0) enemy.slowTimer -= dt;
      if (enemy.freezeTimer > 0) enemy.freezeTimer -= dt;
      if (enemy.stunTimer > 0) enemy.stunTimer -= dt;
      if (enemy.disableTimer > 0) enemy.disableTimer -= dt;
      if (enemy.hp <= 0) {
        _killEnemy(enemy);
        continue;
      }
      if (enemy.freezeTimer > 0 || enemy.stunTimer > 0) continue;
      final dx = playerX - enemy.x;
      final dy = playerY - enemy.y;
      final distance = math.sqrt(dx * dx + dy * dy);
      final canSee = _hasLineOfSight(enemy.x, enemy.y, playerX, playerY);
      final speedFactor = enemy.slowTimer > 0 ? 0.42 : 1.0;
      if (distance > enemy.range * 0.78 && canSee) {
        final step = enemy.speed * speedFactor * dt;
        final nx = enemy.x + dx / math.max(distance, 0.001) * step;
        final ny = enemy.y + dy / math.max(distance, 0.001) * step;
        if (!_isWall(nx, enemy.y)) enemy.x = nx;
        if (!_isWall(enemy.x, ny)) enemy.y = ny;
      } else if (canSee && enemy.attackTimer <= 0 && distance <= enemy.range + 0.5 && enemy.disableTimer <= 0) {
        final isRanged = enemy.kind == 'archer' || enemy.kind == 'tech' || enemy.kind == 'overlord';
        _hurtPlayer(enemy.damage * (isRanged ? 1 : 1.2));
        enemy.attackTimer = enemy.kind == 'overlord' ? 1.15 : (isRanged ? 1.7 : 1.25);
      }
    }

    if (allyTimer > 0) {
      allyAttack -= dt;
      if (allyAttack <= 0 && enemies.isNotEmpty) {
        final target = enemies.reduce((a, b) => _distance(a.x, a.y, playerX, playerY) < _distance(b.x, b.y, playerX, playerY) ? a : b);
        target.hp -= 14;
        target.flashTimer = 0.15;
        allyAttack = 0.8;
        if (target.hp <= 0) _killEnemy(target);
      }
    }

    _collectPickups();
    _checkExit();
    if (keys.contains(LogicalKeyboardKey.space) || keys.contains(LogicalKeyboardKey.enter)) cast();
    notifyListeners();
  }

  double _distance(double x1, double y1, double x2, double y2) => math.sqrt(math.pow(x2 - x1, 2) + math.pow(y2 - y1, 2));
  double _wrapAngle(double angle) {
    while (angle < -math.pi) angle += math.pi * 2;
    while (angle > math.pi) angle -= math.pi * 2;
    return angle;
  }

  void _hurtPlayer(double amount) {
    if (godMode || invulnerable > 0) return;
    health -= amount;
    invulnerable = 0.35;
    if (health <= 0) {
      health = 0;
      gameOver = true;
      message = 'Sua essência foi consumida.';
    }
  }

  void _killEnemy(Enemy enemy) {
    if (!enemies.contains(enemy)) return;
    enemies.remove(enemy);
    kills++;
    mana = math.min(100.0, mana + 8.0).toDouble();
    if (_random.nextDouble() < (difficulty == Difficulty.easy ? 0.35 : 0.16)) {
      pickups.add(RunePickup(enemy.x, enemy.y, 'mana'));
    }
  }

  void _collectPickups() {
    for (final pickup in pickups.toList()) {
      if (_distance(playerX, playerY, pickup.x, pickup.y) < 0.58) {
        pickups.remove(pickup);
        if (pickup.spellId == 'mana') {
          mana = math.min(100.0, mana + 35.0).toDouble();
          _say('Fragmento de mana: +35');
        } else {
          unlocked.add(pickup.spellId);
          selectedId = pickup.spellId;
          _say('Nova magia: ${spellBook[pickup.spellId]!.name}');
        }
      }
    }
  }

  void _checkExit() {
    if (enemies.isNotEmpty) return;
    for (var y = 0; y < grid.length; y++) {
      final x = grid[y].indexOf('E');
      if (x >= 0 && _distance(playerX, playerY, x + 0.5, y + 0.5) < 0.85) {
        if (isLastLevel) {
          won = true;
          message = 'O fluxo do tempo está sob seu domínio.';
        } else {
          levelIndex++;
          loadLevel();
        }
        return;
      }
    }
  }

  void cast() {
    if (paused || gameOver || won || cooldown > 0) return;
    final spell = selectedSpell;
    if (!unlocked.contains(spell.id)) return;
    if (mana < spell.cost) {
      _say('Mana insuficiente.');
      return;
    }
    mana -= spell.cost;
    cooldown = spell.id == 'time' ? 1.7 : (spell.tier == 3 ? 0.75 : 0.48);
    castFlash = 0.28;
    lastCast = spell.id;

    final targets = <(Enemy, double, double)>[];
    for (final enemy in enemies) {
      final dx = enemy.x - playerX;
      final dy = enemy.y - playerY;
      final distance = math.sqrt(dx * dx + dy * dy);
      final angle = _wrapAngle(math.atan2(dy, dx) - direction).abs();
      if (distance < 11 && angle < (spell.id == 'quake' || spell.id == 'time' ? math.pi : 0.25) && _hasLineOfSight(playerX, playerY, enemy.x, enemy.y)) {
        targets.add((enemy, distance, angle));
      }
    }
    targets.sort((a, b) => a.$2.compareTo(b.$2));

    switch (spell.id) {
      case 'fire':
        if (targets.isNotEmpty) { targets.first.$1.hp -= spell.damage; targets.first.$1.burnTimer = 3.2; }
        break;
      case 'water':
        if (targets.isNotEmpty) { targets.first.$1.hp -= spell.damage; targets.first.$1.slowTimer = 4; }
        break;
      case 'earth':
        if (targets.isNotEmpty) { targets.first.$1.hp -= spell.damage; targets.first.$1.stunTimer = 1.1; }
        break;
      case 'air':
        if (targets.isNotEmpty) {
          final target = targets.first.$1;
          target.hp -= spell.damage;
          final push = 1.1;
          final nx = target.x + math.cos(direction) * push;
          final ny = target.y + math.sin(direction) * push;
          if (!_isWall(nx, target.y)) target.x = nx;
          if (!_isWall(target.x, ny)) target.y = ny;
        }
        break;
      case 'magma':
        for (final item in targets.where((e) => e.$2 < 3.1)) { item.$1.hp -= spell.damage * (1 - item.$2 * 0.12); item.$1.burnTimer = 2.5; }
        break;
      case 'ice':
        if (targets.isNotEmpty) { targets.first.$1.hp -= spell.damage; targets.first.$1.freezeTimer = 3.5; }
        break;
      case 'quake':
        for (final item in targets.where((e) => e.$2 < 4.5)) { item.$1.hp -= spell.damage; item.$1.stunTimer = 1.6; }
        break;
      case 'lightning':
        if (targets.isNotEmpty) {
          targets.first.$1.hp -= spell.damage;
          if (targets.length > 1 && targets[1].$2 < 7) targets[1].$1.hp -= spell.damage * 0.55;
        }
        break;
      case 'darkness':
        if (targets.isNotEmpty) targets.first.$1.hp -= spell.damage;
        health = math.min(difficulty == Difficulty.easy ? 125.0 : 100.0, health + 12.0).toDouble();
        break;
      case 'light':
        for (final item in targets.where((e) => e.$2 < 5.5)) item.$1.hp -= spell.damage * 0.85;
        health = math.min(difficulty == Difficulty.easy ? 125.0 : 100.0, health + 20.0).toDouble();
        break;
      case 'summon':
        allyTimer = 18;
        allyAttack = 0.1;
        break;
      case 'tech':
        if (targets.isNotEmpty) {
          targets.first.$1.hp -= spell.damage;
          targets.first.$1.disableTimer = 3.5;
        }
        for (final item in targets.where((e) => e.$1.kind == 'tech')) item.$1.disableTimer = 5;
        // A magia toma o controle de uma sentinela arcana por alguns instantes.
        allyTimer = 12;
        allyAttack = 0.1;
        break;
      case 'time':
        // O segredo não é só dano: paralisa o campo inteiro por oito segundos.
        for (final enemy in enemies.toList()) {
          enemy.hp -= 190;
          enemy.freezeTimer = 8;
          enemy.stunTimer = 8;
        }
        break;
    }

    for (final enemy in enemies.toList()) {
      if (enemy.hp <= 0) _killEnemy(enemy);
    }
    _say('${spell.name} lançada!');
    notifyListeners();
  }

  void selectNextSpell(int direction) {
    final choices = unlocked.map((id) => spellBook[id]!).toList()..sort((a, b) => a.tier != b.tier ? a.tier.compareTo(b.tier) : a.name.compareTo(b.name));
    if (choices.isEmpty) return;
    final current = choices.indexWhere((spell) => spell.id == selectedId);
    selectedId = choices[(current + direction + choices.length) % choices.length].id;
    notifyListeners();
  }

  void applyCheat(String rawCode) {
    final code = rawCode.trim().toUpperCase().replaceAll(' ', '');
    switch (code) {
      case 'CHRONOS':
      case 'TEMPOETERNO':
      case 'TIMEGOD':
        unlocked.add('time');
        timeUnlocked = true;
        selectedId = 'time';
        mana = 100;
        _say('SEGREDO DESBLOQUEADO: MAGIA DO TEMPO.');
        break;
      case 'ARCANUM':
      case 'ALLRUNES':
        unlocked.addAll(spellBook.keys);
        timeUnlocked = true;
        selectedId = 'time';
        mana = 100;
        _say('Todas as runas foram reveladas.');
        break;
      case 'GODMODE':
        godMode = !godMode;
        _say(godMode ? 'Invulnerabilidade ativada.' : 'Invulnerabilidade desativada.');
        break;
      case 'FULLMANA':
        mana = 100;
        health = difficulty == Difficulty.easy ? 125 : 100;
        _say('Vida e mana restauradas.');
        break;
      case 'EXTERMINATE':
        for (final enemy in enemies.toList()) _killEnemy(enemy);
        _say('Todos os inimigos desta área foram removidos.');
        break;
      case 'REVEAL':
        revealMap = !revealMap;
        _say(revealMap ? 'Mapa revelado.' : 'Mapa oculto novamente.');
        break;
      default:
        _say('Código desconhecido. Consulte o grimório de cheats.');
    }
    notifyListeners();
  }

  void _say(String text) {
    message = text;
    messageTimer = 2.5;
  }

  void togglePause() {
    paused = !paused;
    notifyListeners();
  }
}

class MainMenu extends StatefulWidget {
  const MainMenu({super.key});
  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> {
  Difficulty difficulty = Difficulty.medium;
  GameState? activeGame;

  @override
  void dispose() {
    activeGame?.dispose();
    super.dispose();
  }

  void _startGame() {
    final game = GameState()..start(difficulty);
    activeGame?.dispose();
    activeGame = game;
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => GameScreen(game: game)));
  }

  void _showCheats() {
    showDialog<void>(context: context, builder: (context) => const _CheatDialog());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF17112E), Color(0xFF090B16), Color(0xFF21101D)]),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 780),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.hourglass_top_rounded, size: 58, color: _gold),
                    const SizedBox(height: 12),
                    const Text('RUNAS DO TEMPO', textAlign: TextAlign.center, style: TextStyle(fontSize: 38, fontWeight: FontWeight.w900, letterSpacing: 4, color: Colors.white)),
                    const SizedBox(height: 8),
                    const Text('UM FPS DE MAGIA EM 3 ATOS', style: TextStyle(letterSpacing: 2, color: _cyan, fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 28),
                    const Text('Colete runas, domine elementos e atravesse três dimensões. No fim, encare o Devorador de Eras.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, height: 1.5, fontSize: 15)),
                    const SizedBox(height: 28),
                    const Align(alignment: Alignment.centerLeft, child: Text('DIFICULDADE', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5, color: _gold))),
                    const SizedBox(height: 10),
                    SegmentedButton<Difficulty>(
                      segments: const [
                        ButtonSegment(value: Difficulty.easy, label: Text('Fácil')),
                        ButtonSegment(value: Difficulty.medium, label: Text('Média')),
                        ButtonSegment(value: Difficulty.hard, label: Text('Difícil')),
                      ],
                      selected: {difficulty},
                      onSelectionChanged: (value) => setState(() => difficulty = value.first),
                    ),
                    const SizedBox(height: 10),
                    Text(difficulty.detail, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white60, fontSize: 12)),
                    const SizedBox(height: 26),
                    SizedBox(
                      width: 260,
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: _startGame,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('INICIAR JOGO', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                        style: FilledButton.styleFrom(backgroundColor: const Color(0xFF7657DF), foregroundColor: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton.icon(onPressed: _showCheats, icon: const Icon(Icons.auto_awesome), label: const Text('GRIMÓRIO DE CHEAT CODES')),
                    const SizedBox(height: 18),
                    const Text('WASD: mover  •  ← → / Q-E: girar  •  ESPAÇO: conjurar  •  TAB: trocar magia', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 11)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CheatDialog extends StatelessWidget {
  const _CheatDialog();
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF171C2D),
      title: const Text('GRIMÓRIO DE CÓDIGOS', style: TextStyle(letterSpacing: 1.2, fontWeight: FontWeight.w900)),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Durante a partida, pressione R para inserir um código. O código secreto é o mais poderoso.', style: TextStyle(color: Colors.white70, height: 1.4)),
              const SizedBox(height: 16),
              _cheatLine('CHRONOS', 'Desbloqueia a magia secreta do TEMPO.' , secret: true),
              _cheatLine('ARCANUM', 'Desbloqueia todas as magias, incluindo Tempo.'),
              _cheatLine('GODMODE', 'Alterna invulnerabilidade.'),
              _cheatLine('FULLMANA', 'Restaura vida e mana.'),
              _cheatLine('EXTERMINATE', 'Elimina todos os inimigos da fase atual.'),
              _cheatLine('REVEAL', 'Alterna a revelação completa do minimapa.'),
              const SizedBox(height: 14),
              const SizedBox(height: 8),
              const Text('Pressione R durante o jogo para abrir o campo de código.', style: TextStyle(color: Colors.white38, fontSize: 11)),
            ],
          ),
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('FECHAR'))],
    );
  }

  Widget _cheatLine(String code, String description, {bool secret = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 112, child: Text(code, style: TextStyle(color: secret ? _gold : _cyan, fontWeight: FontWeight.w900, letterSpacing: 0.7))),
          Expanded(child: Text(description, style: const TextStyle(color: Colors.white70, fontSize: 12))),
        ]),
      );
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.game});
  final GameState game;
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  Timer? timer;
  DateTime lastTick = DateTime.now();
  final TextEditingController cheatController = TextEditingController();
  GameState get game => widget.game;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      final now = DateTime.now();
      final dt = now.difference(lastTick).inMicroseconds / 1000000;
      lastTick = now;
      game.update(dt);
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    cheatController.dispose();
    super.dispose();
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    final down = event is! KeyUpEvent;
    if (event is KeyDownEvent || event is KeyRepeatEvent || event is KeyUpEvent) {
      game.setKey(event.logicalKey, down);
      if (event is KeyDownEvent && down && event.logicalKey == LogicalKeyboardKey.escape) game.togglePause();
      if (event is KeyDownEvent && down && event.logicalKey == LogicalKeyboardKey.digit1) game.selectedId = 'fire';
      if (event is KeyDownEvent && down && event.logicalKey == LogicalKeyboardKey.keyR) _openCheats();
      if (event is KeyDownEvent && down && event.logicalKey == LogicalKeyboardKey.tab) game.selectNextSpell(1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _openCheats() {
    cheatController.clear();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF171C2D),
        title: const Text('INSERIR CHEAT CODE'),
        content: TextField(controller: cheatController, autofocus: true, textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(hintText: 'CHRONOS', border: OutlineInputBorder())),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCELAR')),
          FilledButton(onPressed: () { game.applyCheat(cheatController.text); Navigator.pop(context); }, child: const Text('APLICAR')),
        ],
      ),
    );
  }

  void _hold(LogicalKeyboardKey key, bool down) => game.setKey(key, down);

  Widget _holdButton(IconData icon, LogicalKeyboardKey key, {double size = 50}) => GestureDetector(
        onTapDown: (_) => _hold(key, true),
        onTapUp: (_) => _hold(key, false),
        onTapCancel: () => _hold(key, false),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: Colors.black.withOpacity(0.45), border: Border.all(color: Colors.white24), borderRadius: BorderRadius.circular(14)),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async { game.togglePause(); return false; },
      child: Scaffold(
        body: Focus(
          autofocus: true,
          onKeyEvent: _handleKey,
          child: AnimatedBuilder(
            animation: game,
            builder: (context, _) => LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 650;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    CustomPaint(painter: RaycasterPainter(game)),
                    ..._worldSprites(constraints.maxWidth, constraints.maxHeight),
                    Positioned(
                      left: constraints.maxWidth * 0.015,
                      bottom: isWide ? 54 : 104,
                      width: constraints.maxWidth * 0.34,
                      height: constraints.maxHeight * 0.40,
                      child: IgnorePointer(
                        child: ColorFiltered(
                          colorFilter: ColorFilter.mode(game.selectedSpell.color.withOpacity(0.22), BlendMode.screen),
                          child: Image.asset('assets/player/magic_hand.png', fit: BoxFit.contain, alignment: Alignment.bottomLeft),
                        ),
                      ),
                    ),
                    Positioned(left: 12, top: 12, child: _topInfo()),
                    Positioned(right: 12, top: 12, child: _topActions()),
                    Positioned(left: 0, right: 0, bottom: isWide ? 12 : 90, child: _spellBar(isWide)),
                    if (game.messageTimer > 0) Positioned(left: 0, right: 0, top: 62, child: Center(child: _messageToast())),
                    if (isWide) Positioned(left: 16, bottom: 18, child: _desktopHints()),
                    if (!isWide) ...[
                      Positioned(left: 14, bottom: 14, child: _mobilePad()),
                      Positioned(right: 14, bottom: 14, child: _mobileActions()),
                    ],
                    if (game.paused) _overlay(title: 'PAUSADO', subtitle: 'O tempo também precisa respirar.', buttons: [
                      _overlayButton('CONTINUAR', game.togglePause),
                      _overlayButton('CHEAT CODES', _openCheats),
                      _overlayButton('SAIR AO MENU', () => Navigator.pop(context)),
                    ]),
                    if (game.gameOver) _overlay(title: 'FIM DE JOGO', subtitle: 'A cripta ficou com sua essência. Tente outra estratégia.', buttons: [
                      _overlayButton('RECOMEÇAR', () { game.start(game.difficulty); }),
                      _overlayButton('MENU', () => Navigator.pop(context)),
                    ]),
                    if (game.won) _overlay(title: 'ERA CONQUISTADA', subtitle: 'Você derrotou o Devorador de Eras e dominou a magia do tempo.', buttons: [
                      _overlayButton('JOGAR NOVAMENTE', () { game.start(game.difficulty); }),
                      _overlayButton('MENU', () => Navigator.pop(context)),
                    ]),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _worldSprites(double width, double height) {
    final result = <Widget>[];
    const fov = math.pi / 3;
    for (final enemy in game.enemies) {
      final dx = enemy.x - game.playerX;
      final dy = enemy.y - game.playerY;
      final distance = math.sqrt(dx * dx + dy * dy);
      if (distance < 0.35 || distance > 13 || !game._hasLineOfSight(game.playerX, game.playerY, enemy.x, enemy.y)) continue;
      var angle = math.atan2(dy, dx) - game.direction;
      while (angle < -math.pi) angle += math.pi * 2;
      while (angle > math.pi) angle -= math.pi * 2;
      if (angle.abs() > fov * 0.78) continue;
      final x = (0.5 + angle / fov) * width;
      final spriteH = (height / distance * (enemy.kind == 'overlord' ? 1.55 : 0.92)).clamp(38.0, height * 0.82).toDouble();
      final spriteW = spriteH * (enemy.kind == 'overlord' ? 0.60 : 0.58);
      final asset = switch (enemy.kind) {
        'overlord' => 'assets/enemies/boss.png',
        'tech' => 'assets/enemies/tech.png',
        'shade' || 'archer' || 'golem' => 'assets/enemies/psychic.png',
        _ => 'assets/enemies/cultist.png',
      };
      result.add(Positioned(
        left: x - spriteW / 2,
        top: height * 0.51 - spriteH / 2,
        width: spriteW,
        height: spriteH,
        child: IgnorePointer(child: Opacity(
          opacity: enemy.flashTimer > 0 ? 1 : 0.96,
          child: Image.asset(asset, fit: BoxFit.contain, filterQuality: FilterQuality.medium),
        )),
      ));
    }
    return result;
  }

  Widget _topInfo() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('FASE ${game.currentLevel}/3  •  ${levels[game.levelIndex].name}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 0.8, color: _gold)),
          const SizedBox(height: 5),
          _bar('VIDA', game.health / (game.difficulty == Difficulty.easy ? 125 : 100), const Color(0xFFFF626D)),
          const SizedBox(height: 4),
          _bar('MANA', game.mana / 100, _cyan),
          const SizedBox(height: 3),
          Text('INIMIGOS: ${game.enemies.length}  •  ABATES: ${game.kills}', style: const TextStyle(fontSize: 9, color: Colors.white70)),
        ]),
      );

  Widget _bar(String label, double value, Color color) => Row(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(width: 37, child: Text(label, style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.white70))),
        Container(width: 112, height: 7, decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(5)), child: Align(alignment: Alignment.centerLeft, child: FractionallySizedBox(widthFactor: value.clamp(0.0, 1.0).toDouble(), child: Container(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(5)))))),
      ]);

  Widget _topActions() => Row(children: [
        _smallIconButton(Icons.auto_awesome, _openCheats, tooltip: 'Cheat codes'),
        const SizedBox(width: 6),
        _smallIconButton(Icons.pause_rounded, game.togglePause, tooltip: 'Pausar'),
      ]);

  Widget _smallIconButton(IconData icon, VoidCallback onTap, {String? tooltip}) => Tooltip(message: tooltip ?? '', child: Material(color: _panel, borderRadius: BorderRadius.circular(10), child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(10), child: Container(width: 42, height: 42, decoration: BoxDecoration(border: Border.all(color: Colors.white12), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: _gold)))));

  Widget _spellBar(bool wide) => Center(
        child: Container(
          constraints: BoxConstraints(maxWidth: wide ? 620 : 420),
          margin: const EdgeInsets.symmetric(horizontal: 12),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(color: _panel, border: Border.all(color: Colors.white12), borderRadius: BorderRadius.circular(14)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(onPressed: () => game.selectNextSpell(-1), visualDensity: VisualDensity.compact, icon: const Icon(Icons.chevron_left, color: Colors.white)),
            Flexible(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('${game.selectedSpell.symbol}  ${game.selectedSpell.name}', overflow: TextOverflow.ellipsis, style: TextStyle(color: game.selectedSpell.color, fontWeight: FontWeight.w900, letterSpacing: 1)),
              Text('CUSTO ${game.selectedSpell.cost.toInt()} MANA  •  ${game.unlocked.length} RUNAS', style: const TextStyle(fontSize: 8, color: Colors.white54)),
            ])),
            IconButton(onPressed: () => game.selectNextSpell(1), visualDensity: VisualDensity.compact, icon: const Icon(Icons.chevron_right, color: Colors.white)),
            const SizedBox(width: 4),
            FilledButton(onPressed: game.cast, style: FilledButton.styleFrom(backgroundColor: game.selectedSpell.color.withOpacity(0.9), foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10)), child: const Text('LANÇAR', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 10))),
          ]),
        ),
      );

  Widget _desktopHints() => Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(8)), child: const Text('WASD mover  •  ← → olhar  •  ESPAÇO lançar  •  Q/E girar  •  R cheats  •  TAB trocar', style: TextStyle(fontSize: 9, color: Colors.white70)));

  Widget _mobilePad() => Column(mainAxisSize: MainAxisSize.min, children: [
        _holdButton(Icons.keyboard_arrow_up, LogicalKeyboardKey.arrowUp, size: 46),
        const SizedBox(height: 4),
        Row(mainAxisSize: MainAxisSize.min, children: [
          _holdButton(Icons.keyboard_arrow_left, LogicalKeyboardKey.keyA, size: 46),
          const SizedBox(width: 4),
          _holdButton(Icons.keyboard_arrow_down, LogicalKeyboardKey.arrowDown, size: 46),
          const SizedBox(width: 4),
          _holdButton(Icons.keyboard_arrow_right, LogicalKeyboardKey.keyD, size: 46),
        ]),
      ]);

  Widget _mobileActions() => Column(mainAxisSize: MainAxisSize.min, children: [
        Row(mainAxisSize: MainAxisSize.min, children: [
          _holdButton(Icons.rotate_left, LogicalKeyboardKey.arrowLeft, size: 46),
          const SizedBox(width: 6),
          _holdButton(Icons.rotate_right, LogicalKeyboardKey.arrowRight, size: 46),
        ]),
        const SizedBox(height: 6),
        SizedBox(width: 98, height: 48, child: FilledButton(onPressed: game.cast, style: FilledButton.styleFrom(backgroundColor: const Color(0xFF8C69EB), foregroundColor: Colors.white), child: const Text('MAGIA', style: TextStyle(fontWeight: FontWeight.w900)))),
      ]);

  Widget _messageToast() => Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), decoration: BoxDecoration(color: Colors.black.withOpacity(0.72), borderRadius: BorderRadius.circular(20), border: Border.all(color: _gold.withOpacity(0.45))), child: Text(game.message, style: const TextStyle(color: _gold, fontWeight: FontWeight.bold, fontSize: 11)));

  Widget _overlay({required String title, required String subtitle, required List<Widget> buttons}) => Container(
        color: Colors.black.withOpacity(0.78),
        child: Center(child: Container(width: 340, padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: const Color(0xFF171C2D), borderRadius: BorderRadius.circular(18), border: Border.all(color: _gold.withOpacity(0.55))), child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 2, color: _gold)),
          const SizedBox(height: 8),
          Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, height: 1.4)),
          const SizedBox(height: 20),
          ...buttons.map((button) => Padding(padding: const EdgeInsets.only(bottom: 8), child: SizedBox(width: double.infinity, child: button))),
        ]))),
      );

  Widget _overlayButton(String text, VoidCallback action) => FilledButton(onPressed: action, style: FilledButton.styleFrom(backgroundColor: const Color(0xFF7657DF), foregroundColor: Colors.white), child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.8)));
}

class RaycasterPainter extends CustomPainter {
  RaycasterPainter(this.game);
  final GameState game;
  static const double fov = math.pi / 3;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final levelColor = levels[game.levelIndex].theme;
    final sky = Paint()..shader = const LinearGradient(colors: [Color(0xFF10162A), Color(0xFF34263D)], begin: Alignment.topCenter, end: Alignment.bottomCenter).createShader(Rect.fromLTWH(0, 0, w, h / 2));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h / 2), sky);
    final floor = Paint()..shader = LinearGradient(colors: [const Color(0xFF22202C), levelColor.withOpacity(0.23), const Color(0xFF080A12)], begin: Alignment.topCenter, end: Alignment.bottomCenter).createShader(Rect.fromLTWH(0, h / 2, w, h / 2));
    canvas.drawRect(Rect.fromLTWH(0, h / 2, w, h / 2), floor);

    final rayCount = (w / 3).round().clamp(120, 300).toInt();
    final zBuffer = List<double>.filled(rayCount, 30);
    final stripWidth = w / rayCount;
    final planeX = -math.sin(game.direction) * math.tan(fov / 2);
    final planeY = math.cos(game.direction) * math.tan(fov / 2);

    for (var i = 0; i < rayCount; i++) {
      final cameraX = 2 * i / rayCount - 1;
      final rayDirX = math.cos(game.direction) + planeX * cameraX;
      final rayDirY = math.sin(game.direction) + planeY * cameraX;
      var mapX = game.playerX.floor();
      var mapY = game.playerY.floor();
      final deltaDistX = rayDirX == 0 ? 1e30 : (1 / rayDirX).abs();
      final deltaDistY = rayDirY == 0 ? 1e30 : (1 / rayDirY).abs();
      var stepX = 0;
      var stepY = 0;
      var sideDistX = 0.0;
      var sideDistY = 0.0;
      if (rayDirX < 0) { stepX = -1; sideDistX = (game.playerX - mapX) * deltaDistX; }
      else { stepX = 1; sideDistX = (mapX + 1.0 - game.playerX) * deltaDistX; }
      if (rayDirY < 0) { stepY = -1; sideDistY = (game.playerY - mapY) * deltaDistY; }
      else { stepY = 1; sideDistY = (mapY + 1.0 - game.playerY) * deltaDistY; }
      var hit = false;
      var side = 0;
      var guard = 0;
      while (!hit && guard < 64) {
        guard++;
        if (sideDistX < sideDistY) { sideDistX += deltaDistX; mapX += stepX; side = 0; }
        else { sideDistY += deltaDistY; mapY += stepY; side = 1; }
        if (mapY < 0 || mapY >= game.grid.length || mapX < 0 || mapX >= game.grid[mapY].length) { hit = true; }
        else if (game.grid[mapY][mapX] == '#') { hit = true; }
      }
      var distance = side == 0 ? (mapX - game.playerX + (1 - stepX) / 2) / (rayDirX == 0 ? 0.0001 : rayDirX) : (mapY - game.playerY + (1 - stepY) / 2) / (rayDirY == 0 ? 0.0001 : rayDirY);
      distance = distance.abs().clamp(0.08, 30.0).toDouble();
      zBuffer[i] = distance;
      final lineHeight = (h / distance).clamp(1.0, h * 2.5).toDouble();
      final top = (h - lineHeight) / 2;
      final shade = ((1 / (1 + distance * 0.11)).clamp(0.16, 1.0) * (side == 1 ? 0.72 : 1.0)).toDouble();
      final wallColor = Color.lerp(const Color(0xFF252A3F), levelColor, 0.48)!.withOpacity(shade);
      canvas.drawRect(Rect.fromLTWH(i * stripWidth, top, stripWidth + 1, lineHeight), Paint()..color = wallColor);
      if (distance < 5) {
        canvas.drawRect(Rect.fromLTWH(i * stripWidth, top, stripWidth + 1, 1), Paint()..color = Colors.white.withOpacity(0.045));
      }
    }

    _drawSprites(canvas, size, zBuffer, stripWidth);
    _drawCrosshair(canvas, size);
    _drawMinimap(canvas, size);
    _drawHud(canvas, size);
    if (game.castFlash > 0) canvas.drawRect(Offset.zero & size, Paint()..color = game.selectedSpell.color.withOpacity((game.castFlash / 0.28) * 0.10));
  }

  void _drawSprites(Canvas canvas, Size size, List<double> zBuffer, double stripWidth) {
    final objects = <_RenderObject>[];
    for (final enemy in game.enemies) {
      objects.add(_RenderObject(enemy.x, enemy.y, enemy: enemy));
    }
    for (final pickup in game.pickups) {
      objects.add(_RenderObject(pickup.x, pickup.y, pickup: pickup));
    }
    // Portal de saída sempre aparece, mas só acende depois da limpeza da sala.
    for (var y = 0; y < game.grid.length; y++) {
      final x = game.grid[y].indexOf('E');
      if (x >= 0) objects.add(_RenderObject(x + 0.5, y + 0.5, isExit: true));
    }
    objects.sort((a, b) => _dist(b.x, b.y).compareTo(_dist(a.x, a.y)));
    for (final object in objects) {
      final dx = object.x - game.playerX;
      final dy = object.y - game.playerY;
      final distance = math.sqrt(dx * dx + dy * dy);
      final angle = _normalAngle(math.atan2(dy, dx) - game.direction);
      if (angle.abs() > fov * 0.75 || distance < 0.15) continue;
      final screenX = (0.5 + angle / fov) * size.width;
      final col = (screenX / stripWidth).floor().clamp(0, zBuffer.length - 1).toInt();
      if (distance > zBuffer[col] + 0.35) continue;
      final scale = object.enemy?.size ?? (object.isExit ? 1.2 : 0.55);
      final spriteHeight = (size.height / distance * scale).clamp(7.0, size.height * 1.3).toDouble();
      final spriteWidth = spriteHeight * (object.enemy?.kind == 'overlord' ? 0.88 : 0.62);
      final centerY = size.height * 0.52;
      final rect = Rect.fromCenter(center: Offset(screenX, centerY), width: spriteWidth, height: spriteHeight);
      if (object.enemy != null) {
        _drawEnemy(canvas, rect, object.enemy!, distance);
      } else if (object.pickup != null) {
        _drawPickup(canvas, rect, object.pickup!, distance);
      } else if (object.isExit) {
        _drawExit(canvas, rect, distance);
      }
    }
  }

  void _drawEnemy(Canvas canvas, Rect rect, Enemy enemy, double distance) {
    final Color color = switch (enemy.kind) {
      'crawler' => const Color(0xFF9CDE72),
      'imp' => const Color(0xFFFF704F),
      'archer' => const Color(0xFFCF9CFB),
      'golem' => const Color(0xFFB48B65),
      'shade' => const Color(0xFF8B70D6),
      'tech' => const Color(0xFF59D8D2),
      'overlord' => const Color(0xFFDA4D75),
      _ => Colors.red,
    };
    final glow = Paint()..color = color.withOpacity(0.18);
    canvas.drawOval(rect.inflate(rect.width * 0.18), glow);
    final body = rect.deflate(rect.width * 0.13);
    final bodyPaint = Paint()..color = enemy.flashTimer > 0 ? Colors.white : color.withOpacity((1 - distance / 24).clamp(0.35, 1.0).toDouble());
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(body.left, body.top + body.height * 0.24, body.width, body.height * 0.7), Radius.circular(body.width * 0.22)), bodyPaint);
    canvas.drawCircle(Offset(body.center.dx, body.top + body.height * 0.2), body.width * 0.3, bodyPaint);
    final eyePaint = Paint()..color = const Color(0xFF190E1C);
    canvas.drawCircle(Offset(body.center.dx - body.width * 0.12, body.top + body.height * 0.19), math.max(1.5, body.width * 0.045).toDouble(), eyePaint);
    canvas.drawCircle(Offset(body.center.dx + body.width * 0.12, body.top + body.height * 0.19), math.max(1.5, body.width * 0.045).toDouble(), eyePaint);
    if (enemy.kind == 'overlord') {
      final horn = Paint()..color = const Color(0xFFFFC0CB);
      final path = Path()..moveTo(body.left + body.width * 0.18, body.top + body.height * 0.08)..lineTo(body.left, body.top - body.height * 0.12)..lineTo(body.left + body.width * 0.34, body.top + body.height * 0.13)..close()
        ..moveTo(body.right - body.width * 0.18, body.top + body.height * 0.08)..lineTo(body.right, body.top - body.height * 0.12)..lineTo(body.right - body.width * 0.34, body.top + body.height * 0.13)..close();
      canvas.drawPath(path, horn);
    }
    final barWidth = rect.width * 0.8;
    final barRect = Rect.fromLTWH(rect.center.dx - barWidth / 2, rect.top - 8, barWidth, 3.5);
    canvas.drawRect(barRect, Paint()..color = Colors.black.withOpacity(0.65));
    canvas.drawRect(Rect.fromLTWH(barRect.left, barRect.top, barWidth * (enemy.hp / enemy.maxHp).clamp(0.0, 1.0).toDouble(), barRect.height), Paint()..color = const Color(0xFFFF5964));
    if (rect.width > 28) {
      _text(canvas, enemy.kind == 'overlord' ? 'DEVORADOR' : enemy.kind.toUpperCase(), Offset(rect.center.dx, rect.bottom + 2), 8, Colors.white, center: true, bold: true);
    }
  }

  void _drawPickup(Canvas canvas, Rect rect, RunePickup pickup, double distance) {
    final spell = spellBook[pickup.spellId];
    final color = pickup.spellId == 'mana' ? _cyan : (spell?.color ?? _gold);
    final center = rect.center;
    final radius = math.max(3.5, rect.width * 0.23).toDouble();
    canvas.drawCircle(center, radius * 1.7, Paint()..color = color.withOpacity(0.18));
    canvas.drawCircle(center, radius, Paint()..color = color);
    canvas.drawCircle(center, radius * 0.45, Paint()..color = Colors.white.withOpacity(0.8));
    if (rect.width > 26) _text(canvas, pickup.spellId == 'mana' ? 'MANA' : spell!.name, Offset(center.dx, rect.bottom + 2), 8, color, center: true, bold: true);
  }

  void _drawExit(Canvas canvas, Rect rect, double distance) {
    final color = game.exitOpen ? const Color(0xFF67F3B5) : const Color(0xFF8C485D);
    final portalRect = Rect.fromCenter(center: rect.center, width: rect.width * 0.65, height: rect.height * 0.9);
    canvas.drawOval(portalRect.inflate(5), Paint()..color = color.withOpacity(game.exitOpen ? 0.24 : 0.08));
    canvas.drawOval(portalRect, Paint()..color = color.withOpacity(0.2)..style = PaintingStyle.fill);
    canvas.drawOval(portalRect, Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = math.max(2.0, rect.width * 0.045).toDouble());
    if (rect.width > 25) _text(canvas, game.exitOpen ? 'SAÍDA' : 'SELADA', Offset(rect.center.dx, rect.bottom + 2), 8, color, center: true, bold: true);
  }

  void _drawCrosshair(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()..color = Colors.white.withOpacity(0.76)..strokeWidth = 1.5;
    canvas.drawLine(center.translate(-7, 0), center.translate(-2, 0), paint);
    canvas.drawLine(center.translate(2, 0), center.translate(7, 0), paint);
    canvas.drawLine(center.translate(0, -7), center.translate(0, -2), paint);
    canvas.drawLine(center.translate(0, 2), center.translate(0, 7), paint);
  }

  void _drawMinimap(Canvas canvas, Size size) {
    final mapW = game.grid.first.length;
    final mapH = game.grid.length;
    final cell = math.min(7.0, math.min(size.width * 0.19 / mapW, size.height * 0.29 / mapH)).toDouble();
    final left = size.width - mapW * cell - 15;
    final top = 75.0;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(left - 5, top - 5, mapW * cell + 10, mapH * cell + 10), const Radius.circular(7)), Paint()..color = Colors.black.withOpacity(0.68));
    for (var y = 0; y < mapH; y++) {
      for (var x = 0; x < mapW; x++) {
        final wall = game.grid[y][x] == '#';
        final color = wall ? const Color(0xFF8B829C) : const Color(0xFF28283A);
        canvas.drawRect(Rect.fromLTWH(left + x * cell, top + y * cell, cell - 0.5, cell - 0.5), Paint()..color = color);
      }
    }
    if (game.revealMap) {
      for (final enemy in game.enemies) {
        canvas.drawCircle(Offset(left + enemy.x * cell, top + enemy.y * cell), math.max(1.4, cell * 0.23).toDouble(), Paint()..color = const Color(0xFFFF626D));
      }
    }
    for (final pickup in game.pickups) {
      canvas.drawCircle(Offset(left + pickup.x * cell, top + pickup.y * cell), math.max(1.2, cell * 0.18).toDouble(), Paint()..color = _gold);
    }
    final player = Offset(left + game.playerX * cell, top + game.playerY * cell);
    canvas.drawCircle(player, math.max(2.4, cell * 0.32).toDouble(), Paint()..color = _cyan);
    final end = player + Offset(math.cos(game.direction), math.sin(game.direction)) * cell * 0.9;
    canvas.drawLine(player, end, Paint()..color = Colors.white..strokeWidth = 1.5);
  }

  void _drawHud(Canvas canvas, Size size) {
    final spell = game.selectedSpell;
    final bottom = Rect.fromLTWH(0, size.height - 4, size.width, 4);
    canvas.drawRect(bottom, Paint()..color = spell.color.withOpacity(0.75));
    if (game.allyTimer > 0) _text(canvas, 'GUARDIÃO ${game.allyTimer.ceil()}s', Offset(size.width / 2, size.height * 0.19), 11, const Color(0xFF8EF0B2), center: true, bold: true);
  }

  void _text(Canvas canvas, String text, Offset position, double fontSize, Color color, {bool center = false, bool bold = false}) {
    final painter = TextPainter(text: TextSpan(text: text, style: TextStyle(color: color, fontSize: fontSize, fontWeight: bold ? FontWeight.bold : FontWeight.normal, shadows: const [Shadow(color: Colors.black, blurRadius: 3)])), textDirection: TextDirection.ltr, textAlign: center ? TextAlign.center : TextAlign.left)..layout();
    painter.paint(canvas, center ? Offset(position.dx - painter.width / 2, position.dy) : position);
  }

  double _dist(double x, double y) => math.sqrt(math.pow(x - game.playerX, 2) + math.pow(y - game.playerY, 2));
  double _normalAngle(double angle) {
    while (angle < -math.pi) angle += math.pi * 2;
    while (angle > math.pi) angle -= math.pi * 2;
    return angle;
  }

  @override
  bool shouldRepaint(covariant RaycasterPainter oldDelegate) => true;
}

class _RenderObject {
  _RenderObject(this.x, this.y, {this.enemy, this.pickup, this.isExit = false});
  final double x;
  final double y;
  final Enemy? enemy;
  final RunePickup? pickup;
  final bool isExit;
}
