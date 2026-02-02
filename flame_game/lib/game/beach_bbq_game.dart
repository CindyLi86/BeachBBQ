import 'dart:async';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../components/meat_component.dart';
import '../components/grill_slot_component.dart';
import '../components/sauce_component.dart';
import '../components/order_ticket_component.dart';
import '../components/plate_component.dart';
import '../components/trash_component.dart';
import '../components/judgment_component.dart';
import '../models/meat_type.dart';
import '../models/meat_state.dart';
import '../models/sauce_type.dart';
import '../audio/audio_manager.dart';
import 'game_state.dart';

class BeachBBQGame extends FlameGame {
  final GameState gameState = GameState();
  final AudioManager audioManager = AudioManager();
  final List<MeatComponent> rawMeatComponents = [];
  final List<GrillSlotComponent> grillSlots = [];
  final List<SauceComponent> sauceComponents = [];
  final List<OrderTicketComponent> orderTickets = [];
  final List<MeatComponent> floatingMeatComponents = []; // Meat not on grill
  PlateComponent? plateComponent;
  TrashComponent? trashComponent;
  TimerComponent? updateTimer;
  TextComponent? debugMessageComponent;
  MeatComponent? currentlyDraggingMeat; // Track the meat being dragged
  bool _isProcessingDragEnd = false; // Track if we're processing a drag end event
  
  // Starting parameters for the level
  int startingLevel;
  int startingCoins;
  int startingSlots;
  
  BeachBBQGame({
    this.startingLevel = 1,
    this.startingCoins = 0,
    this.startingSlots = 4,
  });

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // Initialize audio manager
    await audioManager.initialize();
    _setupGame();
    // Start the level immediately after countdown
    startLevel();
    overlays.add('gameUI');
  }

  void _setupGame() {
    // Background
    add(RectangleComponent(
      size: size,
      paint: Paint()..color = Colors.blue.shade100,
    ));

    // Add debug message component at top center
    debugMessageComponent = TextComponent(
      text: '',
      position: Vector2(size.x / 2, 20),
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.black,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    add(debugMessageComponent!);

    // Left panel - Raw meat
    _setupRawMeatPanel();

    // Center - Grill area
    _setupGrillArea();

    // Right panel - Sauces
    _setupSaucePanel();

    // Top - Orders
    _setupOrderArea();

    // Plate for serving
    _setupPlate();

    // Trash
    _setupTrash();

    // Start update timer
    updateTimer = TimerComponent(
      period: 0.1,
      repeat: true,
      onTick: () {
        if (gameState.status == GameStatus.playing) {
          gameState.updateCookingMeats();
          _updateGrillSlots();
        }
      },
    );
    add(updateTimer!);
  }

  void _setupRawMeatPanel() {
    final startY = size.y * 0.3; // Moved down (was 0.2)
    final spacing = 120.0; // Increased gap by 50% (was 80.0)
    final meatSize = Vector2(120, 90); // Match sauce UI size

    // Beef
    final beefMeat = MeatState(type: MeatType.beef);
    final beefComponent = MeatComponent(
      meat: beefMeat,
      position: Vector2(20, startY),
      size: meatSize,
      isInventoryItem: true,
      isDraggable: false, // Inventory items are not draggable
      onTapCallback: () {
        _createDraggedMeatFromInventory(MeatType.beef, Vector2(20, startY));
      },
    );
    add(beefComponent);
    rawMeatComponents.add(beefComponent);

    // Chicken
    final chickenMeat = MeatState(type: MeatType.chicken);
    final chickenComponent = MeatComponent(
      meat: chickenMeat,
      position: Vector2(20, startY + spacing),
      size: meatSize,
      isInventoryItem: true,
      isDraggable: false,
      onTapCallback: () {
        _createDraggedMeatFromInventory(MeatType.chicken, Vector2(20, startY + spacing));
      },
    );
    add(chickenComponent);
    rawMeatComponents.add(chickenComponent);

    // Fish
    final fishMeat = MeatState(type: MeatType.fish);
    final fishComponent = MeatComponent(
      meat: fishMeat,
      position: Vector2(20, startY + spacing * 2),
      size: meatSize,
      isInventoryItem: true,
      isDraggable: false,
      onTapCallback: () {
        _createDraggedMeatFromInventory(MeatType.fish, Vector2(20, startY + spacing * 2));
      },
    );
    add(fishComponent);
    rawMeatComponents.add(fishComponent);
  }

  void _createDraggedMeatFromInventory(MeatType type, Vector2 startPosition) {
    final newMeat = MeatState(type: type);
    final meatSize = Vector2(120, 90); // Match sauce UI size
    
    late final MeatComponent draggedMeat;
    draggedMeat = MeatComponent(
      meat: newMeat,
      position: startPosition.clone(),
      size: meatSize,
      isDraggable: true,
      isInventoryItem: false,
      onDragStartCallback: () {
        currentlyDraggingMeat = draggedMeat;
      },
      onDragEndCallback: () {
        _isProcessingDragEnd = true;
        // Since meat uses center anchor, position is already at center
        final dropPosition = draggedMeat.position;
        _handleRawMeatDragEnd(newMeat, dropPosition);
        // Remove the dragged meat after drop attempt
        draggedMeat.removeFromParent();
        // Clear flags and allow updates to resume after current frame
        currentlyDraggingMeat = null;
        Future.microtask(() {
          _isProcessingDragEnd = false;
          _updateGrillSlots();
        });
      },
    );
    
    add(draggedMeat);
    // Immediately trigger a drag start to ensure proper tracking
    Future.microtask(() {
      currentlyDraggingMeat = draggedMeat;
    });
  }

  void _handleRawMeatDragEnd(MeatState meat, Vector2 dropPosition) {
    // Check collision with grill slots (for raw meat)
    // Create a new meat instance for the grill
    if (meat.status == MeatStatus.raw) {
      for (int i = 0; i < grillSlots.length; i++) {
        final slot = grillSlots[i];
        final localPos = dropPosition - slot.position;
        if (localPos.x >= 0 &&
            localPos.x <= slot.size.x &&
            localPos.y >= 0 &&
            localPos.y <= slot.size.y &&
            gameState.grillSlots[i].isEmpty) {
          // Create new meat instance
          final newMeat = MeatState(type: meat.type);
          if (gameState.placeMeatOnGrill(newMeat, i)) {
            _showDebugMessage('Timer starts');
            audioManager.playGrillSizzle(); // Play sizzle sound when placing meat
            _updateGrillSlots();
          }
          return;
        }
      }
    }
  }

  void _showDebugMessage(String message) {
    debugMessageComponent?.text = message;
    // Clear message after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (debugMessageComponent != null) {
        debugMessageComponent!.text = '';
      }
    });
  }

  void _setupGrillArea() {
    final centerX = size.x * 0.45; // Moved left to better center the grill (was 0.5)
    final centerY = size.y * 0.6;
    final slotSize = Vector2(100, 100);
    final spacing = 120.0;

    // Show 8 slots total (4 unlocked, 4 locked)
    final totalSlots = 8;
    final slotsPerRow = 4;
    
    for (int i = 0; i < totalSlots; i++) {
      final row = i ~/ slotsPerRow;
      final col = i % slotsPerRow;
      final startX = centerX - (slotsPerRow * spacing) / 2 + spacing / 2;
      
      if (i < gameState.unlockedSlots) {
        // Unlocked slot
        final slot = gameState.grillSlots[i];
        final slotComponent = GrillSlotComponent(
          slot: slot,
          slotIndex: i,
          position: Vector2(startX + col * spacing, centerY + row * (spacing + 20)),
          size: slotSize,
          onMeatDropped: (meat, index) {
            if (gameState.placeMeatOnGrill(meat, index)) {
              _updateGrillSlots();
            }
          },
          onFlip: () {
            gameState.flipMeat(i);
            audioManager.playGrillSizzle(); // Play sizzle sound when flipping meat
          },
        );
        add(slotComponent);
        grillSlots.add(slotComponent);
      } else {
        // Locked slot
        final lockedSlot = RectangleComponent(
          position: Vector2(startX + col * spacing, centerY + row * (spacing + 20)),
          size: slotSize,
          paint: Paint()..color = Colors.grey.shade400,
        );
        add(lockedSlot);
        
        // Add lock icon
        final lockIcon = TextComponent(
          text: '🔒',
          position: lockedSlot.position + lockedSlot.size / 2,
          anchor: Anchor.center,
          textRenderer: TextPaint(
            style: const TextStyle(
              fontSize: 32,
            ),
          ),
        );
        add(lockIcon);
      }
    }
  }

  void recreateGrillArea() {
    // Remove all existing grill slot components
    for (final slot in grillSlots) {
      slot.removeFromParent();
    }
    grillSlots.clear();
    
    // Remove locked slot visuals (need to find and remove RectangleComponents and TextComponents)
    // This is a bit tricky, so we'll remove all components in the grill area
    final List<Component> toRemove = [];
    for (final component in children) {
      if (component is RectangleComponent) {
        // Check if it's in the grill area (rough check)
        final pos = component.position;
        if (pos.y > size.y * 0.5 && pos.y < size.y * 0.8) {
          toRemove.add(component);
        }
      } else if (component is TextComponent) {
        // Check if it's a lock icon in the grill area
        final pos = component.position;
        if (pos.y > size.y * 0.5 && pos.y < size.y * 0.8) {
          toRemove.add(component);
        }
      }
    }
    for (final component in toRemove) {
      component.removeFromParent();
    }
    
    // Recreate the grill area with updated slots
    _setupGrillArea();
    
    // Update grill slots to show current state
    _updateGrillSlots();
  }

  void _setupSaucePanel() {
    final panelX = size.x * 0.85;
    final startY = size.y * 0.2;
    final spacing = 160.0; // Increased gap by 2x (was 80.0)
    final sauceSize = Vector2(120, 90); // Increased size by 50% (was 80x60)

    final bbqSauce = SauceComponent(
      sauceType: SauceType.bbq,
      position: Vector2(panelX, startY),
      size: sauceSize,
      onSauceApplied: (meat, sauce) {
        meat.applySauce(sauce);
        audioManager.playSaucePour(); // Play sauce sound when applying sauce
        _updateGrillSlots();
      },
    );
    add(bbqSauce);
    sauceComponents.add(bbqSauce);

    final teriyakiSauce = SauceComponent(
      sauceType: SauceType.teriyaki,
      position: Vector2(panelX, startY + spacing),
      size: sauceSize,
      onSauceApplied: (meat, sauce) {
        meat.applySauce(sauce);
        audioManager.playSaucePour(); // Play sauce sound when applying sauce
        _updateGrillSlots();
      },
    );
    add(teriyakiSauce);
    sauceComponents.add(teriyakiSauce);

    final hotSauce = SauceComponent(
      sauceType: SauceType.hot,
      position: Vector2(panelX, startY + spacing * 2),
      size: sauceSize,
      onSauceApplied: (meat, sauce) {
        meat.applySauce(sauce);
        audioManager.playSaucePour(); // Play sauce sound when applying sauce
        _updateGrillSlots();
      },
    );
    add(hotSauce);
    sauceComponents.add(hotSauce);
  }

  void _setupOrderArea() {
    // Orders will be added dynamically
  }

  void _setupPlate() {
    // Calculate position between 3rd and 4th grill slots (indices 2 and 3)
    final grillCenterX = size.x * 0.45;
    final grillCenterY = size.y * 0.6;
    final grillSpacing = 120.0;
    final slotsPerRow = 4;
    
    // Calculate where slots start
    final startX = grillCenterX - (slotsPerRow * grillSpacing) / 2 + grillSpacing / 2;
    // Position between slot 2 and slot 3: average of their centers
    final slot2CenterX = startX + 2 * grillSpacing;
    final slot3CenterX = startX + 3 * grillSpacing;
    final plateX = (slot2CenterX + slot3CenterX) / 2; // Between slots 2 and 3
    final plateY = grillCenterY - 120; // Above the grill with clearance
    
    plateComponent = PlateComponent(
      position: Vector2(plateX, plateY),
      radius: 50,
      audioManager: audioManager, // Pass audio manager to plate
      onOrderServed: (order, meat, judgment, coinsEarned) {
        // Remove meat from grill if it's on grill
        for (int i = 0; i < gameState.grillSlots.length; i++) {
          if (gameState.grillSlots[i].meat == meat) {
            gameState.removeMeatFromGrill(i);
            break;
          }
        }
        
        // Determine if this was a good cook
        bool isGoodCook = (judgment == JudgmentType.perfect || judgment == JudgmentType.good) && coinsEarned > 0;
        
        // Update game state - only if order is not null (meaning a match was found)
        if (order != null) {
          gameState.serveOrder(order, meat, isGoodCook, coinsEarned);
        }
        _updateGrillSlots();
        _updateOrders();
      },
    );
    add(plateComponent!);
  }

  void _setupTrash() {
    trashComponent = TrashComponent(
      position: Vector2(size.x * 0.85, size.y * 0.8),
      size: Vector2(60, 60),
      onDiscard: () {
        gameState.discardMeat();
      },
    );
    add(trashComponent!);
  }

  void _updateGrillSlots() {
    // IMPORTANT: Don't remove/recreate components while dragging to prevent visual glitches
    // If there's an active drag OR we're processing a drag end, skip the full update
    if (currentlyDraggingMeat != null || _isProcessingDragEnd) {
      // During drag or drag-end processing, only update status messages if needed
      if (currentlyDraggingMeat != null) {
        for (int i = 0; i < grillSlots.length; i++) {
          final slotMeat = gameState.grillSlots[i].meat;
          if (slotMeat != null && slotMeat.status == MeatStatus.burned && slotMeat != currentlyDraggingMeat!.meat) {
            // Only show overcooked message for non-dragged meat
            _showDebugMessage('Meat overcooked');
          }
        }
      }
      return; // Skip full update during drag or drag-end processing
    }
    
    // First, remove all existing meat components that are on grill
    // (they're direct children of the game, not the slots)
    // BUT don't remove floating meats (in sauce zones) or currently dragging meat
    final meatComponentsToRemove = children.whereType<MeatComponent>().where((m) => 
      !m.isInventoryItem && 
      !floatingMeatComponents.contains(m) && // Don't remove floating meats
      m != currentlyDraggingMeat // Don't remove currently dragging meat (extra safety)
    ).toList();
    for (final meat in meatComponentsToRemove) {
      meat.removeFromParent();
    }
    
    // Safety check: ensure lists are in sync
    if (grillSlots.length > gameState.grillSlots.length) {
      return; // Lists out of sync, skip this update
    }
    
    for (int i = 0; i < grillSlots.length; i++) {
      final slot = grillSlots[i];
      final slotMeat = gameState.grillSlots[i].meat;
      
      if (slotMeat != null) {
        // Check if meat is overcooked
        if (slotMeat.status == MeatStatus.burned) {
          _showDebugMessage('Meat overcooked');
        }

        // Create meat component as a direct child of game (not slot)
        // Position it at the center of the slot (component will use center anchor)
        late final MeatComponent meatComponent;
        meatComponent = MeatComponent(
          meat: slotMeat,
          position: slot.position + Vector2(10, 10), // Top-left corner position (will be adjusted to center in component)
          size: slot.size - Vector2(20, 20),
          isDraggable: true, // Always draggable
          onDragStartCallback: () {
            currentlyDraggingMeat = meatComponent;
            slotMeat.pauseCooking(); // Pause cooking timer when dragging
          },
          onDragEndCallback: () {
            _isProcessingDragEnd = true;
            // Get absolute position for collision detection (already at center due to center anchor)
            final absolutePos = meatComponent.position;
            _handleMeatDragEnd(slotMeat, absolutePos, i, meatComponent);
            // Clear both flags after processing completes
            currentlyDraggingMeat = null;
            // Schedule update for next frame to ensure all processing is done
            Future.microtask(() {
              _isProcessingDragEnd = false;
              _updateGrillSlots();
            });
          },
          onTapCallback: () {
            // Always trigger visual flip animation on tap
            meatComponent.playFlipAnimation();
            
            // Only update game logic if meat is in cookable state
            if (slotMeat.status == MeatStatus.cookingFirstSide || 
                slotMeat.status == MeatStatus.readyToFlip ||
                slotMeat.status == MeatStatus.cookingSecondSide) {
              gameState.flipMeat(i);
              audioManager.playGrillSizzle(); // Play sizzle sound when flipping meat
              if (slotMeat.isFlipped) {
                _showDebugMessage('Meat flipped, timer switched and continue');
              } else {
                _showDebugMessage('Meat flipped, timer switched');
              }
              // Defer the update to prevent interfering with potential drag events
              Future.microtask(() => _updateGrillSlots());
            }
          },
        );
        add(meatComponent); // Add to game, not slot
      }
    }
  }

  void _updateOrders() {
    // Remove old orders
    for (final ticket in orderTickets) {
      ticket.removeFromParent();
    }
    orderTickets.clear();

    // Add new orders
    final startX = size.x * 0.2;
    final startY = 85.0; // Moved down to be below the brown banner (was 50.0)
    final spacing = 130.0;

    for (int i = 0; i < gameState.activeOrders.length; i++) {
      final order = gameState.activeOrders[i];
      final ticket = OrderTicketComponent(
        order: order,
        position: Vector2(startX + i * spacing, startY),
        size: Vector2(120, 80),
        onSelected: null, // No need to select orders anymore
        onExpired: (expiredOrder) {
          // Handle expired order
          gameState.removeExpiredOrder(expiredOrder);
          audioManager.playOrderFailed(); // Play fail sound if available
          _updateOrders(); // Refresh the order display
        },
      );
      add(ticket);
      orderTickets.add(ticket);
    }
  }

  void _handleFloatingMeatDragEnd(MeatState meat, Vector2 dropPosition, MeatComponent meatComponent) {
    // Check collision with sauce components (can apply another sauce or stay in same zone)
    for (final sauce in sauceComponents) {
      if (sauce.tryDropMeat(meat, dropPosition)) {
        // Keep meat at current position in sauce zone
        return;
      }
    }

    // Check collision with plate
    if (plateComponent != null) {
      if (plateComponent!.tryDropMeat(meat, meatComponent, dropPosition, gameState.activeOrders)) {
        // Meat is being served (fade out animation will be handled by plate)
        floatingMeatComponents.remove(meatComponent);
        // Don't remove immediately, let fade animation complete
        return;
      }
    }

    // Check collision with trash
    if (trashComponent != null) {
      if (trashComponent!.tryDropMeat(meat, dropPosition)) {
        // Remove meat
        floatingMeatComponents.remove(meatComponent);
        meatComponent.removeFromParent();
        return;
      }
    }

    // Check collision with grill slots (can put back on grill ONLY if not sauced)
    if (meat.status != MeatStatus.sauced) {
      for (int i = 0; i < grillSlots.length; i++) {
        final slot = grillSlots[i];
        final localPos = dropPosition - slot.position;
        if (localPos.x >= 0 &&
            localPos.x <= slot.size.x &&
            localPos.y >= 0 &&
            localPos.y <= slot.size.y &&
            gameState.grillSlots[i].isEmpty) {
          // Put meat back on grill
          floatingMeatComponents.remove(meatComponent);
          meatComponent.removeFromParent();
          gameState.placeMeatOnGrill(meat, i);
          // _updateGrillSlots will be called after drag processing completes
          return;
        }
      }
    } else {
      // Check if sauced meat was dropped on grill - if so, return to previous position
      for (int i = 0; i < grillSlots.length; i++) {
        final slot = grillSlots[i];
        final localPos = dropPosition - slot.position;
        if (localPos.x >= 0 &&
            localPos.x <= slot.size.x &&
            localPos.y >= 0 &&
            localPos.y <= slot.size.y) {
          // Restore previous position
          if (meatComponent.userData != null && 
              meatComponent.userData!.containsKey('previousPosition')) {
            meatComponent.position = (meatComponent.userData!['previousPosition'] as Vector2).clone();
          }
          return;
        }
      }
    }

    // Meat stays where it is (in sauce zone or wherever)
  }

  void _handleMeatDragEnd(MeatState meat, Vector2 dropPosition, int sourceSlotIndex, MeatComponent meatComponent) {
    // Check collision with sauce components
    for (final sauce in sauceComponents) {
      if (sauce.tryDropMeat(meat, dropPosition)) {
        // Meat stays in sauce zone and gets sauce applied
        gameState.removeMeatFromGrill(sourceSlotIndex);
        
        // Create a new floating meat component at current position with new callbacks
        late final MeatComponent floatingMeat;
        // Calculate top-left position from center position for proper recreation
        final topLeftPosition = meatComponent.position - meatComponent.size / 2;
        floatingMeat = MeatComponent(
          meat: meat,
          position: topLeftPosition,
          size: meatComponent.size.clone(),
          isDraggable: true,
          onDragStartCallback: () {
            currentlyDraggingMeat = floatingMeat;
            // Store the position before dragging starts
            floatingMeat.userData = {'previousPosition': floatingMeat.position.clone()};
          },
          onDragEndCallback: () {
            _isProcessingDragEnd = true;
            // When dragged again, handle as floating meat (position is already at center)
            final pos = floatingMeat.position;
            _handleFloatingMeatDragEnd(meat, pos, floatingMeat);
            // Clear flags after processing
            currentlyDraggingMeat = null;
            Future.microtask(() {
              _isProcessingDragEnd = false;
              _updateGrillSlots();
            });
          },
          onTapCallback: () {
            // Keep tap functionality if needed
          },
        );
        
        // Remove old component, add new one
        meatComponent.removeFromParent();
        add(floatingMeat);
        floatingMeatComponents.add(floatingMeat);
        // Don't call _updateGrillSlots here - it will be called after drag processing completes
        return;
      }
    }

    // Check collision with plate
    if (plateComponent != null) {
      if (plateComponent!.tryDropMeat(meat, meatComponent, dropPosition, gameState.activeOrders)) {
        // Meat is being served (fade out animation will be handled by plate)
        gameState.removeMeatFromGrill(sourceSlotIndex);
        // Don't remove immediately, let fade animation complete
        // _updateGrillSlots will be called after drag processing completes
        return;
      }
    }

    // Check collision with trash
    if (trashComponent != null) {
      if (trashComponent!.tryDropMeat(meat, dropPosition)) {
        // Remove meat from grill
        gameState.removeMeatFromGrill(sourceSlotIndex);
        meatComponent.removeFromParent();
        // _updateGrillSlots will be called after drag processing completes
        return;
      }
    }

    // Check collision with other grill slots
    for (int i = 0; i < grillSlots.length; i++) {
      if (i == sourceSlotIndex) continue; // Skip source slot
      
      final slot = grillSlots[i];
      final localPos = dropPosition - slot.position;
      if (localPos.x >= 0 &&
          localPos.x <= slot.size.x &&
          localPos.y >= 0 &&
          localPos.y <= slot.size.y &&
          gameState.grillSlots[i].isEmpty) {
        // Move meat to new slot and resume cooking
        gameState.removeMeatFromGrill(sourceSlotIndex);
        meat.resumeCooking(); // Resume before placing on new slot
        gameState.placeMeatOnGrill(meat, i);
        // _updateGrillSlots will be called after drag processing completes
        return;
      }
    }

    // Check if dropped back on the same slot
    final sourceSlot = grillSlots[sourceSlotIndex];
    final localPosSource = dropPosition - sourceSlot.position;
    if (localPosSource.x >= 0 &&
        localPosSource.x <= sourceSlot.size.x &&
        localPosSource.y >= 0 &&
        localPosSource.y <= sourceSlot.size.y) {
      // Dropped back on same slot, resume cooking
      meat.resumeCooking();
      // _updateGrillSlots will be called after drag processing completes
      return;
    }

    // Meat was dropped outside all valid zones - return to original slot and resume cooking
    meat.resumeCooking();
    // _updateGrillSlots will be called after drag processing completes
  }

  void startLevel() {
    gameState.startLevel(
      startingLevel: startingLevel,
      startingCoins: startingCoins,
      startingSlots: startingSlots,
    );
    _updateOrders();
  }

  void nextLevel() {
    // Clear all floating meat components (meat in sauce zones)
    _clearFloatingMeat();
    
    // Proceed to next level
    gameState.nextLevel();
    _updateOrders();
  }

  void _clearFloatingMeat() {
    // Remove all floating meat components
    for (final meat in floatingMeatComponents.toList()) {
      meat.removeFromParent();
    }
    floatingMeatComponents.clear();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (gameState.status == GameStatus.playing) {
      _updateOrders();
    } else if (gameState.status == GameStatus.levelComplete) {
      overlays.remove('gameUI');
      overlays.add('levelComplete');
    }
  }

  @override
  void onRemove() {
    updateTimer?.removeFromParent();
    gameState.dispose();
    audioManager.dispose();
    super.onRemove();
  }
}

