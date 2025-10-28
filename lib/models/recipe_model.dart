class Recipe {
  final int id;
  final String nama;
  final String gambar;
  final List<String> bahan;
  final List<String> langkah;
  final int like;
  final int komentar;

  Recipe({
    required this.id,
    required this.nama,
    required this.gambar,
    required this.bahan,
    required this.langkah,
    required this.like,
    required this.komentar,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] as int,
      nama: json['nama'] as String,
      gambar: json['gambar'] as String,
      bahan: List<String>.from(json['bahan'] ?? []),
      langkah: List<String>.from(json['langkah'] ?? []),
      like: json['like'] as int,
      komentar: json['komentar'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'gambar': gambar,
      'bahan': bahan,
      'langkah': langkah,
      'like': like,
      'komentar': komentar,
    };
  }

  static List<Recipe> listFromJson(List<dynamic> jsonList) {
    return jsonList
        .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
