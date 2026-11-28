class NotificationModel {
  final int id;
  final int userId;
  final String type;
  final String title;
  final String desc;
  final String? link;
  final bool isRead;
  final String? time;
  final String? createdAt;

  NotificationModel({
    required this.id,
    this.userId = 0,
    required this.type,
    required this.title,
    required this.desc,
    this.link,
    this.isRead = false,
    this.time,
    this.createdAt,
  });

  String get description => desc;
  String get displayTime => time ?? '';

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: (map['id'] is num) ? (map['id'] as num).toInt() : 0,
      userId: (map['user_id'] is num) ? (map['user_id'] as num).toInt() : 0,
      type: map['type']?.toString() ?? 'info',
      title: map['title']?.toString() ?? '',
      desc: map['desc']?.toString() ?? map['description']?.toString() ?? '',
      link: map['link']?.toString() ?? map['actionUrl']?.toString(),
      isRead: map['isRead'] == true || map['is_read'] == true,
      time: map['time']?.toString(),
      createdAt: map['created_at']?.toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'type': type,
      'title': title,
      'desc': desc,
      'link': link,
      'isRead': isRead,
      'time': time,
      'created_at': createdAt,
    };
  }

  NotificationModel copyWith({
    int? id,
    int? userId,
    String? type,
    String? title,
    String? desc,
    String? link,
    bool? isRead,
    String? time,
    String? createdAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      title: title ?? this.title,
      desc: desc ?? this.desc,
      link: link ?? this.link,
      isRead: isRead ?? this.isRead,
      time: time ?? this.time,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
