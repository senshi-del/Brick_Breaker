import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../config.dart';

class Brick extends RectangleComponent {
  Brick({
    required super.position,
    required Color color,
  }) : super(
         size: Vector2(brickWidth, brickHeight),
         anchor: Anchor.center,
         paint: Paint()
           ..color = color
           ..style = PaintingStyle.fill,
         children: [RectangleHitbox()],
       );
}
