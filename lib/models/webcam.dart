class Webcam {
  String id;
  String name;

  Webcam({required this.id, required this.name});

  static Webcam fromJson(Map<String, dynamic> json) {
    return Webcam(id: json['id'], name: json['name']);
  }
}
