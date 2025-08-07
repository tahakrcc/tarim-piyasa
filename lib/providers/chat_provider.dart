import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:tarim_piyasa/models/message_model.dart';
import 'package:tarim_piyasa/models/user_model.dart';
import 'package:uuid/uuid.dart';
import 'dart:io';

class ChatProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final Uuid _uuid = const Uuid();

  List<ChatModel> _chats = [];
  List<MessageModel> _currentChatMessages = [];
  ChatModel? _selectedChat;
  bool _isLoading = false;
  String? _error;

  List<ChatModel> get chats => _chats;
  List<MessageModel> get currentChatMessages => _currentChatMessages;
  ChatModel? get selectedChat => _selectedChat;
  bool get isLoading => _isLoading;
  String? get error => _error;

  ChatProvider() {
    _initChatListener();
  }

  void _initChatListener() {
    // Gerçek zamanlı chat dinleyicisi
    _firestore
        .collection('chats')
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .listen((snapshot) {
      _chats = snapshot.docs
          .map((doc) => ChatModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
      notifyListeners();
    });
  }

  Future<void> loadChats(String userId) async {
    _setLoading(true);
    _clearError();

    try {
      final snapshot = await _firestore
          .collection('chats')
          .where('user1Id', isEqualTo: userId)
          .orderBy('updatedAt', descending: true)
          .get();

      final snapshot2 = await _firestore
          .collection('chats')
          .where('user2Id', isEqualTo: userId)
          .orderBy('updatedAt', descending: true)
          .get();

      final allChats = <ChatModel>[];
      
      allChats.addAll(snapshot.docs
          .map((doc) => ChatModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList());
      
      allChats.addAll(snapshot2.docs
          .map((doc) => ChatModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList());

      // Tarihe göre sırala
      allChats.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      
      _chats = allChats;
      _setLoading(false);
    } catch (e) {
      _setError('Sohbetler yüklenemedi: $e');
      _setLoading(false);
    }
  }

  Future<void> loadChatMessages(String chatId) async {
    _setLoading(true);
    _clearError();

    try {
      final snapshot = await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .orderBy('createdAt', descending: false)
          .get();

      _currentChatMessages = snapshot.docs
          .map((doc) => MessageModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();

      _setLoading(false);
    } catch (e) {
      _setError('Mesajlar yüklenemedi: $e');
      _setLoading(false);
    }
  }

  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String receiverId,
    required String content,
    MessageType type = MessageType.text,
    String? imagePath,
    String? filePath,
    String? fileName,
    double? latitude,
    double? longitude,
    String? replyToMessageId,
  }) async {
    try {
      String? imageUrl;
      String? fileUrl;

      // Resim yükleme
      if (imagePath != null && type == MessageType.image) {
        imageUrl = await _uploadImage(imagePath, chatId);
      }

      // Dosya yükleme
      if (filePath != null && type == MessageType.file) {
        fileUrl = await _uploadFile(filePath, chatId, fileName ?? 'file');
      }

      final message = MessageModel(
        id: _uuid.v4(),
        chatId: chatId,
        senderId: senderId,
        receiverId: receiverId,
        content: content,
        type: type,
        status: MessageStatus.sent,
        createdAt: DateTime.now(),
        imageUrl: imageUrl,
        fileUrl: fileUrl,
        fileName: fileName,
        latitude: latitude,
        longitude: longitude,
        replyToMessageId: replyToMessageId,
      );

      // Mesajı Firestore'a kaydet
      await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .doc(message.id)
          .set(message.toMap());

      // Chat'in son mesajını güncelle
      await _firestore.collection('chats').doc(chatId).update({
        'lastMessageId': message.id,
        'lastMessage': message.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Yerel listeye ekle
      _currentChatMessages.add(message);
      notifyListeners();

      // Mesaj durumunu güncelle (gönderildi)
      await _updateMessageStatus(message.id, chatId, MessageStatus.delivered);

    } catch (e) {
      _setError('Mesaj gönderilemedi: $e');
    }
  }

  Future<String> _uploadImage(String imagePath, String chatId) async {
    final file = File(imagePath);
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_${file.path.split('/').last}';
    final ref = _storage.ref().child('chat_images/$chatId/$fileName');
    
    final uploadTask = ref.putFile(file);
    final snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }

  Future<String> _uploadFile(String filePath, String chatId, String fileName) async {
    final file = File(filePath);
    final fileNameWithTimestamp = '${DateTime.now().millisecondsSinceEpoch}_$fileName';
    final ref = _storage.ref().child('chat_files/$chatId/$fileNameWithTimestamp');
    
    final uploadTask = ref.putFile(file);
    final snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }

  Future<void> _updateMessageStatus(String messageId, String chatId, MessageStatus status) async {
    try {
      await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .doc(messageId)
          .update({
        'status': status.toString().split('.').last,
        if (status == MessageStatus.read) 'readAt': FieldValue.serverTimestamp(),
      });

      // Yerel mesajı güncelle
      final index = _currentChatMessages.indexWhere((m) => m.id == messageId);
      if (index != -1) {
        _currentChatMessages[index] = _currentChatMessages[index].copyWith(
          status: status,
          readAt: status == MessageStatus.read ? DateTime.now() : _currentChatMessages[index].readAt,
        );
        notifyListeners();
      }
    } catch (e) {
      print('Mesaj durumu güncellenemedi: $e');
    }
  }

  Future<void> markMessageAsRead(String messageId, String chatId) async {
    await _updateMessageStatus(messageId, chatId, MessageStatus.read);
  }

  Future<void> markAllMessagesAsRead(String chatId, String currentUserId) async {
    try {
      final unreadMessages = _currentChatMessages.where((message) {
        return message.receiverId == currentUserId && 
               message.status != MessageStatus.read;
      }).toList();

      for (final message in unreadMessages) {
        await markMessageAsRead(message.id, chatId);
      }
    } catch (e) {
      print('Mesajlar okundu olarak işaretlenemedi: $e');
    }
  }

  Future<ChatModel?> createOrGetChat(String user1Id, String user2Id) async {
    try {
      // Mevcut chat'i ara
      final existingChat = _chats.firstWhere(
        (chat) => (chat.user1Id == user1Id && chat.user2Id == user2Id) ||
                   (chat.user1Id == user2Id && chat.user2Id == user1Id),
        orElse: () => ChatModel(
          id: '',
          user1Id: '',
          user2Id: '',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );

      if (existingChat.id.isNotEmpty) {
        return existingChat;
      }

      // Yeni chat oluştur
      final chatId = _uuid.v4();
      final chat = ChatModel(
        id: chatId,
        user1Id: user1Id,
        user2Id: user2Id,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _firestore.collection('chats').doc(chatId).set(chat.toMap());
      return chat;
    } catch (e) {
      _setError('Sohbet oluşturulamadı: $e');
      return null;
    }
  }

  Future<void> deleteMessage(String messageId, String chatId) async {
    try {
      await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .doc(messageId)
          .update({
        'isDeleted': true,
      });

      // Yerel mesajı güncelle
      final index = _currentChatMessages.indexWhere((m) => m.id == messageId);
      if (index != -1) {
        _currentChatMessages[index] = _currentChatMessages[index].copyWith(
          isDeleted: true,
        );
        notifyListeners();
      }
    } catch (e) {
      _setError('Mesaj silinemedi: $e');
    }
  }

  Future<void> reportMessage(String messageId, String chatId, String reporterId, String reason) async {
    try {
      await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .doc(messageId)
          .update({
        'reportedBy': FieldValue.arrayUnion([reporterId]),
      });

      // Rapor logunu kaydet
      await _firestore.collection('message_reports').add({
        'messageId': messageId,
        'chatId': chatId,
        'reporterId': reporterId,
        'reason': reason,
        'createdAt': FieldValue.serverTimestamp(),
        'status': 'pending',
      });
    } catch (e) {
      _setError('Mesaj rapor edilemedi: $e');
    }
  }

  Future<void> muteChat(String chatId, String userId, bool muted) async {
    try {
      await _firestore.collection('chats').doc(chatId).update({
        'mutedBy.$userId': muted,
      });

      // Yerel chat'i güncelle
      final index = _chats.indexWhere((c) => c.id == chatId);
      if (index != -1) {
        final updatedMutedBy = Map<String, bool>.from(_chats[index].mutedBy);
        updatedMutedBy[userId] = muted;
        
        _chats[index] = _chats[index].copyWith(
          mutedBy: updatedMutedBy,
        );
        notifyListeners();
      }
    } catch (e) {
      _setError('Sohbet sessize alınamadı: $e');
    }
  }

  Future<void> updateLastSeen(String chatId, String userId) async {
    try {
      await _firestore.collection('chats').doc(chatId).update({
        'lastSeenBy.$userId': FieldValue.serverTimestamp(),
      });

      // Yerel chat'i güncelle
      final index = _chats.indexWhere((c) => c.id == chatId);
      if (index != -1) {
        final updatedLastSeenBy = Map<String, DateTime>.from(_chats[index].lastSeenBy);
        updatedLastSeenBy[userId] = DateTime.now();
        
        _chats[index] = _chats[index].copyWith(
          lastSeenBy: updatedLastSeenBy,
        );
        notifyListeners();
      }
    } catch (e) {
      print('Son görülme zamanı güncellenemedi: $e');
    }
  }

  void setSelectedChat(ChatModel? chat) {
    _selectedChat = chat;
    if (chat != null) {
      loadChatMessages(chat.id);
    } else {
      _currentChatMessages.clear();
    }
    notifyListeners();
  }

  void clearCurrentChat() {
    _selectedChat = null;
    _currentChatMessages.clear();
    notifyListeners();
  }

  // Gerçek zamanlı mesaj dinleyicisi
  void startMessageListener(String chatId) {
    _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .listen((snapshot) {
      _currentChatMessages = snapshot.docs
          .map((doc) => MessageModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
      notifyListeners();
    });
  }

  void stopMessageListener() {
    // Dinleyiciyi durdur (gerekirse)
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  // Okunmamış mesaj sayısını hesapla
  int getUnreadMessageCount(String chatId, String currentUserId) {
    return _currentChatMessages.where((message) {
      return message.receiverId == currentUserId && 
             message.status != MessageStatus.read;
    }).length;
  }

  // Toplam okunmamış mesaj sayısı
  int getTotalUnreadCount(String currentUserId) {
    int total = 0;
    for (final chat in _chats) {
      if (!chat.isMutedBy(currentUserId)) {
        // Bu chat için okunmamış mesaj sayısını hesapla
        // Bu kısım için ayrı bir metod gerekebilir
      }
    }
    return total;
  }
} 