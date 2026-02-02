import 'meat_state.dart';

class GrillSlot {
  MeatState? meat;
  final int index;

  GrillSlot({required this.index});

  bool get isEmpty => meat == null;

  void placeMeat(MeatState meatState) {
    meat = meatState;
    
    // Only initialize cooking times if meat is raw (first time on grill)
    if (meat!.status == MeatStatus.raw) {
      meat!.cookingStartTime = DateTime.now();
      meat!.firstSideStartTime = DateTime.now();
      meat!.currentSide = CookingSide.first;
      meat!.status = MeatStatus.cookingFirstSide;
    }
    
    // Always set isOnGrill to true when placed on grill
    meat!.isOnGrill = true; // Start/resume cooking timer
  }

  MeatState? removeMeat() {
    final removed = meat;
    meat = null;
    return removed;
  }
}

