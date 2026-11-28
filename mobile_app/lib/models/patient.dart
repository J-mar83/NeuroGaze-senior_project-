class Patient {
  String id;
  String name;
  int age;
  String notes;
  String linkCode;
  String? imagePath;

  Patient({
    required this.id,
    required this.name,
    required this.age,
    required this.notes,
    required this.linkCode,
    this.imagePath,
  });
}
