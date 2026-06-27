class ProgressItem {
  final int? id;
  final String judul;
  final String bab;
  final String tanggal;
  final String status;
  final String catatan;

  const ProgressItem({
    this.id,
    required this.judul,
    required this.bab,
    required this.tanggal,
    required this.status,
    required this.catatan,
  });

  ProgressItem copyWith({
    int? id,
    String? judul,
    String? bab,
    String? tanggal,
    String? status,
    String? catatan,
  }) {
    return ProgressItem(
      id: id ?? this.id,
      judul: judul ?? this.judul,
      bab: bab ?? this.bab,
      tanggal: tanggal ?? this.tanggal,
      status: status ?? this.status,
      catatan: catatan ?? this.catatan,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'judul': judul,
      'bab': bab,
      'tanggal': tanggal,
      'status': status,
      'catatan': catatan,
    };
  }

  factory ProgressItem.fromMap(Map<String, Object?> map) {
    return ProgressItem(
      id: map['id'] as int?,
      judul: map['judul'] as String? ?? '',
      bab: map['bab'] as String? ?? '',
      tanggal: map['tanggal'] as String? ?? '',
      status: map['status'] as String? ?? '',
      catatan: map['catatan'] as String? ?? '',
    );
  }
}
