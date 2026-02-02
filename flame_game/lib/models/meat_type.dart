enum MeatType {
  beef,
  chicken,
  fish;

  String get displayName {
    switch (this) {
      case MeatType.beef:
        return 'Beef';
      case MeatType.chicken:
        return 'Chicken';
      case MeatType.fish:
        return 'Fish';
    }
  }

  int get coinReward {
    switch (this) {
      case MeatType.beef:
        return 5;
      case MeatType.chicken:
        return 3;
      case MeatType.fish:
        return 1;
    }
  }

  Duration get totalCookTime {
    switch (this) {
      case MeatType.beef:
        return const Duration(seconds: 30);
      case MeatType.chicken:
        return const Duration(seconds: 20);
      case MeatType.fish:
        return const Duration(seconds: 10);
    }
  }

  Duration get sideCookTime {
    switch (this) {
      case MeatType.beef:
        return const Duration(seconds: 15);
      case MeatType.chicken:
        return const Duration(seconds: 10);
      case MeatType.fish:
        return const Duration(seconds: 5);
    }
  }
}

