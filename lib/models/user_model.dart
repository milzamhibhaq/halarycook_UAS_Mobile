class UserModel {
  final String nama;
  final String email;
  final String? alamat;
  final String? phone;
  final String? gambar;

  UserModel({
    required this.nama,
    required this.email,
    this.alamat,
    this.phone,
    this.gambar,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    nama: json['nama'] ?? '',
    email: json['email'] ?? '',
    alamat: json['alamat'],
    phone: json['phone'],
    gambar: json['gambar'],
  );
}
