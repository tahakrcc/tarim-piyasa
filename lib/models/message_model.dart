enum MessageType {
  text,
  image,
  location,
  file
}

enum MessageStatus {
  sent,
  delivered,
  read,
  failed
}

class MessageModel {
  final String id;
  final String chatId;
  final String senderId;
  final String receiverId;
  final String content;
  final MessageType type;
  final MessageStatus status;
  final DateTime createdAt;
  final DateTime? readAt;
  final String? imageUrl;
  final String? fileUrl;
  final String? fileName;
  final double? latitude;
  final double? longitude;
  final String? replyToMessageId;
  final MessageModel? replyToMessage;
  final bool isDeleted;
  final List<String> reportedBy;

  MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.receiverId,
    required this.content,
    this.type = MessageType.text,
    this.status = MessageStatus.sent,
    required this.createdAt,
    this.readAt,
    this.imageUrl,
    this.fileUrl,
    this.fileName,
    this.latitude,
    this.longitude,
    this.replyToMessageId,
    this.replyToMessage,
    this.isDeleted = false,
    this.reportedBy = const [],
  });

  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      id: map['id'] ?? '',
      chatId: map['chatId'] ?? '',
      senderId: map['senderId'] ?? '',
      receiverId: map['receiverId'] ?? '',
      content: map['content'] ?? '',
      type: MessageType.values.firstWhere(
        (e) => e.toString() == 'MessageType.${map['type']}',
        orElse: () => MessageType.text,
      ),
      status: MessageStatus.values.firstWhere(
        (e) => e.toString() == 'MessageStatus.${map['status']}',
        orElse: () => MessageStatus.sent,
      ),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      readAt: map['readAt'] != null 
          ? (map['readAt'] as Timestamp).toDate() 
          : null,
      imageUrl: map['imageUrl'],
      fileUrl: map['fileUrl'],
      fileName: map['fileName'],
      latitude: map['latitude']?.toDouble(),
      longitude: map['longitude']?.toDouble(),
      replyToMessageId: map['replyToMessageId'],
      replyToMessage: map['replyToMessage'] != null 
          ? MessageModel.fromMap(map['replyToMessage']) 
          : null,
      isDeleted: map['isDeleted'] ?? false,
      reportedBy: List<String>.from(map['reportedBy'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'chatId': chatId,
      'senderId': senderId,
      'receiverId': receiverId,
      'content': content,
      'type': type.toString().split('.').last,
      'status': status.toString().split('.').last,
      'createdAt': createdAt,
      'readAt': readAt,
      'imageUrl': imageUrl,
      'fileUrl': fileUrl,
      'fileName': fileName,
      'latitude': latitude,
      'longitude': longitude,
      'replyToMessageId': replyToMessageId,
      'replyToMessage': replyToMessage?.toMap(),
      'isDeleted': isDeleted,
      'reportedBy': reportedBy,
    };
  }

  MessageModel copyWith({
    String? id,
    String? chatId,
    String? senderId,
    String? receiverId,
    String? content,
    MessageType? type,
    MessageStatus? status,
    DateTime? createdAt,
    DateTime? readAt,
    String? imageUrl,
    String? fileUrl,
    String? fileName,
    double? latitude,
    double? longitude,
    String? replyToMessageId,
    MessageModel? replyToMessage,
    bool? isDeleted,
    List<String>? reportedBy,
  }) {
    return MessageModel(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      content: content ?? this.content,
      type: type ?? this.type,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
      imageUrl: imageUrl ?? this.imageUrl,
      fileUrl: fileUrl ?? this.fileUrl,
      fileName: fileName ?? this.fileName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      replyToMessageId: replyToMessageId ?? this.replyToMessageId,
      replyToMessage: replyToMessage ?? this.replyToMessage,
      isDeleted: isDeleted ?? this.isDeleted,
      reportedBy: reportedBy ?? this.reportedBy,
    );
  }

  bool get isRead => status == MessageStatus.read;
  bool get isDelivered => status == MessageStatus.delivered || status == MessageStatus.read;
}

class ChatModel {
  final String id;
  final String user1Id;
  final String user2Id;
  final String? lastMessageId;
  final MessageModel? lastMessage;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;
  final Map<String, bool> mutedBy;
  final Map<String, DateTime> lastSeenBy;

  ChatModel({
    required this.id,
    required this.user1Id,
    required this.user2Id,
    this.lastMessageId,
    this.lastMessage,
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
    this.mutedBy = const {},
    this.lastSeenBy = const {},
  });

  factory ChatModel.fromMap(Map<String, dynamic> map) {
    return ChatModel(
      id: map['id'] ?? '',
      user1Id: map['user1Id'] ?? '',
      user2Id: map['user2Id'] ?? '',
      lastMessageId: map['lastMessageId'],
      lastMessage: map['lastMessage'] != null 
          ? MessageModel.fromMap(map['lastMessage']) 
          : null,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
      isActive: map['isActive'] ?? true,
      mutedBy: Map<String, bool>.from(map['mutedBy'] ?? {}),
      lastSeenBy: (map['lastSeenBy'] as Map<String, dynamic>?)?.map(
        (key, value) => MapEntry(key, (value as Timestamp).toDate()),
      ) ?? {},
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user1Id': user1Id,
      'user2Id': user2Id,
      'lastMessageId': lastMessageId,
      'lastMessage': lastMessage?.toMap(),
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'isActive': isActive,
      'mutedBy': mutedBy,
      'lastSeenBy': lastSeenBy.map(
        (key, value) => MapEntry(key, value),
      ),
    };
  }

  String getOtherUserId(String currentUserId) {
    return user1Id == currentUserId ? user2Id : user1Id;
  }

  bool isMutedBy(String userId) {
    return mutedBy[userId] ?? false;
  }

  DateTime? getLastSeenBy(String userId) {
    return lastSeenBy[userId];
  }
}

// Timestamp sınıfı (Firebase için)
class Timestamp {
  final DateTime dateTime;
  
  Timestamp(this.dateTime);
  
  DateTime toDate() => dateTime;
  
  factory Timestamp.fromDate(DateTime date) => Timestamp(date);
} 