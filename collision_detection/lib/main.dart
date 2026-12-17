import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/extensions.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart' hide Image, Draggable;

const myCollidablesInfo = '''
Pada contoh ini setiap kali layar diklik / tap maka akan muncul objek lingkaran berwarna bulat penuh
yang dikelilingi pembatas berbentuk lingkaran juga. jika ada dua lingkaran yang bersentuhan maka
keduanya akan berubah warna.
''';
main() {
  final myGame = Circles();
  runApp(GameWidget(game: myGame));
}

class MyCollidable extends PositionComponent
    with HasGameReference<Circles>, CollisionCallbacks {
  late Vector2 velocity;
  final _collisionColor = Colors.amber;
  final _defaultColor = Colors.cyan;
  Color _currentColor = Colors.cyan;
  bool _isWallHit = false;
  bool _isCollision = false;
  final double _speed = 50;
  MyCollidable(Vector2 position)
    : super(position: position, size: Vector2.all(16), anchor: Anchor.center) {
    add(CircleHitbox());
  }
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    final center = game.size / 2;
    velocity = (center - position)..scaleTo(_speed);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_isWallHit) {
      removeFromParent();
      return;
    } else {
      _currentColor = _isCollision ? _collisionColor : _defaultColor;
      position.add(velocity * dt);
      _isCollision = false;
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    //renderHitboxes(canvas);
    final localCenter = (size / 2).toOffset();
    canvas.drawCircle(localCenter, 8, Paint()..color = _currentColor);
  }

  // detek tabrak
  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    if (other is ScreenHitbox) {
      _isWallHit = true;
      return;
    }
    _isCollision = true;
  }
}

class Circles extends FlameGame with HasCollisionDetection, TapCallbacks {
  @override
  bool debugMode = false;
  @override
  Future<void> onLoad() async {
    super.onLoad();
    add(ScreenHitbox());
  }

  @override
  void onTapDown(TapDownEvent event) {
    add(MyCollidable(event.canvasPosition));
  }
}
