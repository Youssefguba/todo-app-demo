enum Flavor {
  develop,
  production,
}

class F {
  static late final Flavor appFlavor;

  static String get name => appFlavor.name;

  static String get title {
    switch (appFlavor) {
      case Flavor.develop:
        return 'Todo Dev App';
      case Flavor.production:
        return 'Todo App';
    }
  }

}
