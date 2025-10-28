# AlleyCat Game

A 2D Flutter game built with Flame engine.

## Current Features

- Background image display (`mainscreen.png`) that scales to fill the screen
- Game loop setup using Flame engine
- Ready for sprite rendering on top of the background

## Getting Started

1. Make sure you have Flutter installed
2. Run `flutter pub get` to install dependencies
3. Run `flutter run -d chrome` to launch in web browser
4. Or run `flutter run -d windows` if you have Visual Studio C++ tools installed

## Adding Sprites

To add sprites on top of the background, use the `GameSprite` helper class:

```dart
// In the onLoad() method of AlleyCatGame
final playerSprite = await GameSprite.create(
  imagePath: 'player.png',  // Add your sprite image to images/ folder
  position: Vector2(100, 100),
  size: Vector2(64, 64),
);
add(playerSprite);
```

## Project Structure

- `lib/main.dart` - Main game class and app entry point
- `lib/game_sprite.dart` - Helper class for managing sprites
- `images/mainscreen.png` - Background image
- `images/` - Add your sprite images here
