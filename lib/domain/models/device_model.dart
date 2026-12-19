class DeviceModel {
  final String id;
  final String title;
  final String room;
  final bool isActive;
  final String value;

  const DeviceModel({
    required this.id,
    required this.title,
    required this.room,
    required this.isActive,
    required this.value,
  });

  DeviceModel copyWith({
    String? title,
    String? room,
    bool? isActive,
    String? value,
  }) => DeviceModel(
    id: id,
    title: title ?? this.title,
    room: room ?? this.room,
    isActive: isActive ?? this.isActive,
    value: value ?? this.value,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'room': room,
    'isActive': isActive,
    'value': value,
  };

  factory DeviceModel.fromJson(Map<String, dynamic> json) => DeviceModel(
    id: json['id'] as String,
    title: json['title'] as String,
    room: json['room'] as String,
    isActive: json['isActive'] as bool,
    value: json['value'] as String,
  );
}
