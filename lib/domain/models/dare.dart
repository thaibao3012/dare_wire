/// Represents a single micro-dare loaded from assets/dares.json.
class Dare {
  final int id;
  final String text;

  const Dare({required this.id, required this.text});

  factory Dare.fromJson(Map<String, dynamic> json) {
    return Dare(id: json['id'] as int, text: json['dare'] as String);
  }
}
