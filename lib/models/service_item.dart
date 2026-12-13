class ServiceItem {
  const ServiceItem({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
  });

  final String id;
  final String title;
  final String description;
  final String iconName;

  factory ServiceItem.fromMap({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return ServiceItem(
      id: id,
      title: data['title'] as String,
      description: data['description'] as String,
      iconName: data['iconName'] as String,
    );
  }

  Map<String, Object> toMap() => {
    'title': title,
    'description': description,
    'iconName': iconName,
  };
}
