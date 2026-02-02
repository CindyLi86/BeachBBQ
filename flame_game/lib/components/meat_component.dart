import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';
import '../models/meat_state.dart';
import '../models/meat_type.dart';

class MeatComponent extends RectangleComponent
    with DragCallbacks, TapCallbacks, HasGameReference {
  final MeatState meat;
  VoidCallback? onDragEndCallback;
  final VoidCallback? onDragStartCallback;
  final VoidCallback? onTapCallback;
  final bool isDraggable;
  final bool isInventoryItem; // New: marks if this is an inventory button
  Map<String, dynamic>? userData; // Store custom data like previous position
  
  SpriteComponent? _spriteComponent;
  bool _spriteLoaded = false;
  bool _isFlipAnimating = false; // Track if flip animation is in progress

  MeatComponent({
    required this.meat,
    required Vector2 position,
    required Vector2 size,
    this.onDragEndCallback,
    this.onDragStartCallback,
    this.onTapCallback,
    this.isDraggable = true,
    this.isInventoryItem = false, // New parameter
  }) : super(
          position: position,
          size: size,
          paint: Paint()..color = Colors.transparent,
        );
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // Set anchor to center for proper flip animation (only for non-inventory items)
    if (!isInventoryItem) {
      anchor = Anchor.center;
      // Adjust position to account for center anchor
      position += size / 2;
      // Initialize scale based on current flip state
      scale.x = meat.isFlipped ? -1.0 : 1.0;
    }
    await _loadSprite();
  }
  
  /// Triggers a visual flip animation along the Y-axis
  void playFlipAnimation() {
    if (_isFlipAnimating) return; // Prevent multiple simultaneous flips
    _isFlipAnimating = true;
    
    // Toggle the visual flip based on current scale (not meat.isFlipped)
    // This allows flipping on every click regardless of game state
    final targetScaleX = scale.x > 0 ? -1.0 : 1.0;
    
    // Create a scale effect that animates the flip
    final flipEffect = ScaleEffect.to(
      Vector2(targetScaleX, 1.0),
      EffectController(
        duration: 0.3, // 300ms flip animation
        curve: Curves.easeInOutCubic,
      ),
      onComplete: () {
        _isFlipAnimating = false;
      },
    );
    
    add(flipEffect);
  }
  
  Future<void> _loadSprite() async {
    try {
      // Only load sprites for fish
      if (meat.type == MeatType.fish) {
        String imagePath;
        if (isInventoryItem) {
          // Inventory fish - with background
          // Sprite.load() prepends 'assets/images/' automatically
          imagePath = 'Fish_Raw_1769210613385.png';
        } else {
          // Cookable fish - no background
          imagePath = 'Fish_Raw_no_background_1769210621813.png';
        }
        
        final sprite = await Sprite.load(imagePath);
        _spriteComponent = SpriteComponent(
          sprite: sprite,
          size: size,
          anchor: Anchor.topLeft,
        );
        add(_spriteComponent!);
        _spriteLoaded = true;
      }
    } catch (e) {
      print('Failed to load fish sprite: $e');
      _spriteLoaded = false;
    }
  }

  Color get _meatColor {
    // Adjust saturation based on cooking status
    MaterialColor baseColor;
    switch (meat.type) {
      case MeatType.beef:
        baseColor = Colors.brown;
        break;
      case MeatType.chicken:
        baseColor = Colors.orange;
        break;
      case MeatType.fish:
        baseColor = Colors.pink;
        break;
    }

    // Adjust shade based on status
    switch (meat.status) {
      case MeatStatus.raw:
        // Lighter/desaturated for raw
        return baseColor[300]!;
      case MeatStatus.cookingFirstSide:
      case MeatStatus.cookingSecondSide:
        // Medium saturation while cooking
        return baseColor[500]!;
      case MeatStatus.readyToFlip:
      case MeatStatus.cooked:
        // Darker/more saturated when cooked
        return baseColor[700]!;
      case MeatStatus.burned:
        // Darkest when overcooked
        return baseColor[900]!;
      case MeatStatus.sauced:
        return baseColor[700]!;
    }
  }

  Color get _statusColor {
    switch (meat.status) {
      case MeatStatus.raw:
      case MeatStatus.cookingFirstSide:
      case MeatStatus.cookingSecondSide:
        return Colors.orange.shade400;
      case MeatStatus.readyToFlip:
        return Colors.yellow.shade600;
      case MeatStatus.cooked:
        return Colors.green.shade600;
      case MeatStatus.burned:
        return Colors.black87;
      case MeatStatus.sauced:
        return Colors.purple.shade600;
    }
  }

  @override
  void render(Canvas canvas) {
    // If sprite is loaded for fish, don't draw the wireframe
    if (meat.type == MeatType.fish && _spriteLoaded) {
      // Draw status border for fish when cooking
      if (!isInventoryItem) {
        final borderPaint = Paint()
          ..color = _statusColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3;
        canvas.drawRRect(
          RRect.fromRectAndRadius(size.toRect(), const Radius.circular(8)),
          borderPaint,
        );
      }
      return;
    }
    
    // Fallback wireframe rendering for beef/chicken or if sprite fails
    final paint = Paint()
      ..color = _meatColor
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = _statusColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawRRect(
      RRect.fromRectAndRadius(size.toRect(), const Radius.circular(8)),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(size.toRect(), const Radius.circular(8)),
      borderPaint,
    );

    // Draw text
    final textPainter = TextPainter(
      text: TextSpan(
        text: meat.type.displayName,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (size.x - textPainter.width) / 2,
        (size.y - textPainter.height) / 2,
      ),
    );
  }

  @override
  bool onDragStart(DragStartEvent event) {
    if (!isDraggable) return false;
    
    // If this is an inventory item, don't move it - create a clone instead
    if (isInventoryItem) {
      onDragStartCallback?.call();
      return false; // Don't drag the inventory button itself
    }
    
    super.onDragStart(event);
    onDragStartCallback?.call();
    priority = 100; // Bring to front when dragging
    return true;
  }

  @override
  bool onDragUpdate(DragUpdateEvent event) {
    if (!isDraggable || isInventoryItem) return false;
    super.onDragUpdate(event);
    // Update position based on the event's delta
    // Compensate for flipped scale: multiply x-delta by scale.x to reverse direction when flipped
    position += Vector2(event.localDelta.x * scale.x, event.localDelta.y);
    return true;
  }

  @override
  bool onDragEnd(DragEndEvent event) {
    if (!isDraggable || isInventoryItem) return false;
    super.onDragEnd(event);
    priority = 0; // Reset priority
    // Call callback with current position
    onDragEndCallback?.call();
    return true;
  }

  @override
  bool onTapDown(TapDownEvent event) {
    if (onTapCallback != null) {
      onTapCallback!();
      return true;
    }
    return false;
  }
}

