import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

class GamePage extends StatelessWidget {
  const GamePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Le Jeu')),
      body: GameWidget(
        game: FlameGame(world: MyWorld()),
      ),
    );
  }
}

class MyWorld extends World {
  @override
  Future<void> onLoad() async {
    add(
      SpriteComponent(
        sprite: await Sprite.load('machine_passe.png'),
        position: Vector2.zero(),
        size: Vector2.all(1000),
        anchor: Anchor.center,
      ),
    );
  }
}
