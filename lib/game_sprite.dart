import 'package:flame/components.dart';

/// A helper class for managing game sprites that will be drawn on top of the background
class GameSprite extends SpriteComponent with HasGameRef {
  final double speed;
  
  GameSprite({
    required String imagePath,
    required Vector2 position,
    Vector2? size,
    this.speed = 200.0,
  }) : super(
          position: position,
          size: size,
        );

  /// Factory constructor to create a sprite with automatic sizing
  static Future<GameSprite> create({
    required String imagePath,
    required Vector2 position,
    Vector2? size,
    double speed = 200.0,
  }) async {
    final sprite = GameSprite(
      imagePath: imagePath,
      position: position,
      size: size,
      speed: speed,
    );
    
    // Load the sprite and assign it
    sprite.sprite = await Sprite.load(imagePath);
    
    return sprite;
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    // Keep sprite within screen bounds
    if (gameRef.size != Vector2.zero()) {
      position.x = position.x.clamp(0, gameRef.size.x - size.x);
      position.y = position.y.clamp(0, gameRef.size.y - size.y);
    }
  }

  /// Move the sprite in a direction
  void moveBy(Vector2 direction, double dt) {
    position.add(direction * speed * dt);
  }

  /// Move to a specific position instantly
  void moveTo(Vector2 targetPosition) {
    position = targetPosition.clone();
  }

  /// Scale the sprite by a factor
  void scaleSprite(double scaleFactor) {
    scale = Vector2.all(scaleFactor);
  }
}