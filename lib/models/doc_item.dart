class DocItem {
  final String name;
  final String type;
  final String size;
  final String date;
  final String status;
  final String? path;
  final String? analysisJson;
  /// Permanent copies of the original photos that make up a camera/gallery scan.
  final List<String> imagePaths;
  const DocItem(this.name, this.type, this.size, this.date, this.status,
      {this.path, this.analysisJson, this.imagePaths = const []});

  DocItem copyWith({String? name, String? status, String? analysisJson}) =>
      DocItem(name ?? this.name, type, size, date, status ?? this.status,
          path: path,
          analysisJson: analysisJson ?? this.analysisJson,
          imagePaths: imagePaths);

  Map<String, dynamic> toJson() => {
        'name': name, 'type': type, 'size': size, 'date': date,
        'status': status, 'path': path, 'analysisJson': analysisJson,
        'imagePaths': imagePaths
      };
  factory DocItem.fromJson(Map<String, dynamic> json) => DocItem(
        json['name'] ?? 'Untitled document',
        json['type'] ?? 'FILE',
        json['size'] ?? '—',
        json['date'] ?? 'Recently added',
        json['status'] ?? 'Ready',
        path: json['path'],
        analysisJson: json['analysisJson'],
        imagePaths: (json['imagePaths'] as List?)
                ?.whereType<String>()
                .toList() ??
            const [],
      );
}
