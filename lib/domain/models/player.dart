class Player {
  final String id;
  final String name;
  final String? avatarFileName;

  Player({
    required this.id,
    required this.name,
    this.avatarFileName,
  });

  Player copyWith({
    String? name,
    String? avatarFileName,
  }) {
    return Player(
      id: id,
      name: name ?? this.name,
      avatarFileName: avatarFileName ?? this.avatarFileName,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'avatarFileName': avatarFileName,
      };

  factory Player.fromMap(Map map) => Player(
        id: map['id'],
        name: map['name'],
        avatarFileName: map['avatarFileName'],
      );
}