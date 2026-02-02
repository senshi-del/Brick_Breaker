import 'dart:async';
import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'components/components.dart';
import 'config.dart';

class BrickBreaker extends FlameGame
    with HasCollisionDetection, KeyboardEvents {
  BrickBreaker()
    : super(
        camera: CameraComponent.withFixedResolution(
          width: gameWidth,
          height: gameHeight,
        ),
      );

  final rand = math.Random();
  double get width => size.x;
  double get height => size.y;
  double get difficultyModifier => _difficultyModifier;

  int _score = 0;
  int _lives = startingLives;
  int _nextSpeedScore = scoreSpeedStep;
  double _difficultyModifier = baseDifficultyModifier;
  bool _isGameOver = false;

  late final TextComponent _scoreText;
  late final TextComponent _livesText;
  TextComponent? _gameOverText;

  void spawnBall() {
    if (_isGameOver) {
      return;
    }
    world.add(
      Ball(
        radius: ballRadius,
        position: size / 2,
        velocity: Vector2(
          (rand.nextDouble() - 0.5) * width,
          height * 0.2,
        ).normalized()..scale(height / 4),
      ),
    );
  }

  void _updateHud() {
    _scoreText.text = 'Score: $_score';
    _livesText.text = 'Balls: $_lives';
  }

  void onBrickHit() {
    if (_isGameOver) {
      return;
    }
    _score += scorePerBrick;
    if (_score >= _nextSpeedScore) {
      _difficultyModifier += difficultyIncrement;
      _nextSpeedScore += scoreSpeedStep;
    }
    _updateHud();
  }

  void onBallMissed() {
    if (_isGameOver) {
      return;
    }
    _lives -= 1;
    if (_lives <= 0) {
      _lives = 0;
      _updateHud();
      _isGameOver = true;
      pauseEngine();
      _gameOverText = TextComponent(
        text: 'GAME OVER',
        anchor: Anchor.center,
        position: Vector2(width / 2, height / 2),
        textRenderer: TextPaint(
          style: GoogleFonts.pressStart2p(
            color: const Color(0xff1e6091),
            fontSize: 56,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
      camera.viewport.add(_gameOverText!);
      return;
    }
    _updateHud();
    spawnBall();
  }

  @override
  FutureOr<void> onLoad() async {
    super.onLoad();

    camera.viewfinder.anchor = Anchor.topLeft;

    final hudTextPaint = TextPaint(
      style: GoogleFonts.pressStart2p(
        color: const Color(0xff1e6091),
        fontSize: 24,
        fontWeight: FontWeight.w600,
      ),
    );
    _scoreText = TextComponent(
      text: 'Score: 0',
      position: Vector2(16, 16),
      textRenderer: hudTextPaint,
    );
    _livesText = TextComponent(
      text: 'Balls: $_lives',
      position: Vector2(16, 44),
      textRenderer: hudTextPaint,
    );
    camera.viewport.addAll([_scoreText, _livesText]);

    world.add(PlayArea());

    spawnBall();

    world.add(
      Bat(
        size: Vector2(batWidth, batHeight),
        cornerRadius: const Radius.circular(ballRadius / 2),
        position: Vector2(width / 2, height * 0.95),
      ),
    );

    await world.addAll([
      for (var i = 0; i < brickColors.length; i++)
        for (var j = 1; j <= 5; j++)
          Brick(
            position: Vector2(
              (i + 0.5) * brickWidth + (i + 1) * brickGutter,
              (j + 2.0) * brickHeight + j * brickGutter,
            ),
            color: brickColors[i],
          ),
    ]);

    debugMode = true;
  }

  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    if (_isGameOver) {
      return KeyEventResult.ignored;
    }
    super.onKeyEvent(event, keysPressed);
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowLeft:
        world.children.query<Bat>().first.moveBy(-batStep);
      case LogicalKeyboardKey.arrowRight:
        world.children.query<Bat>().first.moveBy(batStep);
    }
    return KeyEventResult.handled;
  }
}
