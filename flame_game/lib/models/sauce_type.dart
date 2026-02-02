enum SauceType {
  bbq,
  teriyaki,
  hot;

  String get displayName {
    switch (this) {
      case SauceType.bbq:
        return 'BBQ';
      case SauceType.teriyaki:
        return 'Teriyaki';
      case SauceType.hot:
        return 'Hot';
    }
  }
}

