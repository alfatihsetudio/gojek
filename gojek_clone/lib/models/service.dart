class Service {
  final int id;
  final String code;
  final String name;
  final String? iconUrl;
  final bool active;

  Service({
    required this.id,
    required this.code,
    required this.name,
    this.iconUrl,
    required this.active,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'] as int,
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      iconUrl: json['icon_url'],
      active: (json['active'] == 1 || json['active'] == true),
    );
  }
}
