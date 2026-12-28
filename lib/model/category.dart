class Category {
  final String name;
  const Category(this.name);

  static const study = Category('study');
  static const personal = Category('personal');
  static const health = Category('health');
  static const work = Category('work');
  static const values = [study, personal, health, work];
}