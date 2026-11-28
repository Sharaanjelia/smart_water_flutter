class ComplaintModel {
  final String id; // ticket_number, e.g. TKT-202611-001
  final int ticketId;
  final String ticketNumber;
  final String title;
  final String description;
  final String category;
  final String status; // PENDING, DIPROSES, SELESAI, DITOLAK
  final String district;
  final String address;
  final String userName;
  final String userPhone;
  final String? imageUrl;
  final String? resolutionNotes;
  final String? resolutionPhotoUrl;
  final int? assignedTo;
  final String? assignedOfficer;
  final String? createdAt;
  final String? updatedAt;

  ComplaintModel({
    required this.id,
    this.ticketId = 0,
    required this.ticketNumber,
    required this.title,
    required this.description,
    required this.category,
    this.status = 'PENDING',
    this.district = 'Payakumbuh Barat',
    this.address = '',
    this.userName = '',
    this.userPhone = '',
    this.imageUrl,
    this.resolutionNotes,
    this.resolutionPhotoUrl,
    this.assignedTo,
    this.assignedOfficer,
    this.createdAt,
    this.updatedAt,
  });

  String? get assignedOfficerName => assignedOfficer;
  bool get isResolved => status.toUpperCase() == 'SELESAI';
  bool get isInProgress =>
      status.toUpperCase() == 'DIPROSES' ||
      status.toUpperCase() == 'DALAM_PROSES' ||
      status.toUpperCase() == 'PROSES';
  bool get isPending =>
      status.toUpperCase() == 'PENDING' || status.toUpperCase() == 'MENUNGGU';

  factory ComplaintModel.fromMap(Map<String, dynamic> map) {
    final rawTicketNumber = map['ticket_number']?.toString() ??
        map['ticketNumber']?.toString() ??
        map['ticketId']?.toString() ??
        map['id']?.toString() ??
        '';

    final intTicketId = (map['ticketId'] is num)
        ? (map['ticketId'] as num).toInt()
        : (map['id'] is num)
            ? (map['id'] as num).toInt()
            : int.tryParse(map['id']?.toString() ?? '0') ?? 0;

    return ComplaintModel(
      id: rawTicketNumber.isNotEmpty ? rawTicketNumber : 'TKT-$intTicketId',
      ticketId: intTicketId,
      ticketNumber:
          rawTicketNumber.isNotEmpty ? rawTicketNumber : 'TKT-$intTicketId',
      title: map['title']?.toString() ?? '',
      description:
          map['description']?.toString() ?? map['desc']?.toString() ?? '',
      category: map['category']?.toString() ?? 'Layanan Umum',
      status: map['status']?.toString().toUpperCase() ?? 'PENDING',
      district: map['district']?.toString() ?? 'Payakumbuh Barat',
      address: map['address']?.toString() ?? map['location']?.toString() ?? '',
      userName: map['userName']?.toString() ??
          map['reporter_name']?.toString() ??
          '',
      userPhone: map['userPhone']?.toString() ??
          map['reporter_phone']?.toString() ??
          map['phone']?.toString() ??
          '',
      imageUrl: map['imageUrl']?.toString() ??
          map['image']?.toString() ??
          map['photo']?.toString(),
      resolutionNotes: map['resolutionNotes']?.toString() ??
          map['resolution_notes']?.toString(),
      resolutionPhotoUrl: map['resolutionPhotoUrl']?.toString() ??
          map['resolution_photo']?.toString(),
      assignedTo: (map['assignedTo'] is num)
          ? (map['assignedTo'] as num).toInt()
          : (map['assigned_to'] is num)
              ? (map['assigned_to'] as num).toInt()
              : null,
      assignedOfficer: map['assignedOfficer']?.toString() ??
          map['assigned_officer']?.toString() ??
          map['assigned_officer_name']?.toString(),
      createdAt: map['createdAt']?.toString() ?? map['created_at']?.toString(),
      updatedAt: map['updatedAt']?.toString() ?? map['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ticketId': ticketId,
      'ticket_number': ticketNumber,
      'title': title,
      'description': description,
      'category': category,
      'status': status,
      'district': district,
      'address': address,
      'userName': userName,
      'userPhone': userPhone,
      'imageUrl': imageUrl,
      'resolutionNotes': resolutionNotes,
      'resolutionPhotoUrl': resolutionPhotoUrl,
      'assignedTo': assignedTo,
      'assignedOfficer': assignedOfficer,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  ComplaintModel copyWith({
    String? id,
    int? ticketId,
    String? ticketNumber,
    String? title,
    String? description,
    String? category,
    String? status,
    String? district,
    String? address,
    String? userName,
    String? userPhone,
    String? imageUrl,
    String? resolutionNotes,
    String? resolutionPhotoUrl,
    int? assignedTo,
    String? assignedOfficer,
    String? createdAt,
    String? updatedAt,
  }) {
    return ComplaintModel(
      id: id ?? this.id,
      ticketId: ticketId ?? this.ticketId,
      ticketNumber: ticketNumber ?? this.ticketNumber,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      status: status ?? this.status,
      district: district ?? this.district,
      address: address ?? this.address,
      userName: userName ?? this.userName,
      userPhone: userPhone ?? this.userPhone,
      imageUrl: imageUrl ?? this.imageUrl,
      resolutionNotes: resolutionNotes ?? this.resolutionNotes,
      resolutionPhotoUrl: resolutionPhotoUrl ?? this.resolutionPhotoUrl,
      assignedTo: assignedTo ?? this.assignedTo,
      assignedOfficer: assignedOfficer ?? this.assignedOfficer,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
