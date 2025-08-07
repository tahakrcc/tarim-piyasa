import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tarim_piyasa/providers/chat_provider.dart';
import 'package:tarim_piyasa/providers/auth_provider.dart';
import 'package:tarim_piyasa/models/chat_model.dart';
import 'package:tarim_piyasa/models/user_model.dart';
import 'package:tarim_piyasa/utils/theme.dart';
import 'package:tarim_piyasa/screens/chat/chat_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';

class ChatTab extends StatefulWidget {
  const ChatTab({super.key});

  @override
  State<ChatTab> createState() => _ChatTabState();
}

class _ChatTabState extends State<ChatTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final chatProvider = Provider.of<ChatProvider>(context, listen: false);
      if (authProvider.currentUser != null) {
        chatProvider.loadChats(authProvider.currentUser!.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        title: const Text('Sohbetler'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: AppTheme.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // Arama özelliği
            },
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              // Menü özelliği
            },
          ),
        ],
      ),
      body: Consumer2<ChatProvider, AuthProvider>(
        builder: (context, chatProvider, authProvider, child) {
          if (chatProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (chatProvider.chats.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: chatProvider.chats.length,
            itemBuilder: (context, index) {
              final chat = chatProvider.chats[index];
              return _buildChatTile(chat, authProvider.currentUser!);
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 80,
            color: AppTheme.grey.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Henüz sohbet yok',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppTheme.grey,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ürün satıcıları ile iletişime geçmek için\nürün detay sayfasından mesaj gönderin',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.grey.withOpacity(0.7),
              fontFamily: 'Poppins',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildChatTile(ChatModel chat, UserModel currentUser) {
    final otherUserId = chat.getOtherUserId(currentUser.id);
    final isMuted = chat.isMutedBy(currentUser.id);
    final lastSeen = chat.getLastSeenBy(otherUserId);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: _buildUserAvatar(otherUserId),
        title: Row(
          children: [
            Expanded(
              child: Text(
                'Kullanıcı $otherUserId', // Bu kısım gerçek kullanıcı adı ile değiştirilecek
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.black,
                  fontFamily: 'Poppins',
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isMuted)
              Icon(
                Icons.volume_off,
                size: 16,
                color: AppTheme.grey,
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (chat.lastMessage != null) ...[
              const SizedBox(height: 4),
              Text(
                chat.lastMessage!.content,
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.grey,
                  fontFamily: 'Poppins',
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 4),
            Row(
              children: [
                if (lastSeen != null) ...[
                  Icon(
                    Icons.access_time,
                    size: 12,
                    color: AppTheme.grey.withOpacity(0.7),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Son görülme: ${DateFormat('dd.MM.yyyy HH:mm').format(lastSeen)}',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.grey.withOpacity(0.7),
                      fontFamily: 'Poppins',
                    ),
                  ),
                ] else ...[
                  Icon(
                    Icons.circle,
                    size: 8,
                    color: AppTheme.primaryGreen,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Çevrimiçi',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.primaryGreen,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                const Spacer(),
                if (chat.lastMessage != null)
                  Text(
                    DateFormat('dd.MM HH:mm').format(chat.lastMessage!.createdAt),
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.grey.withOpacity(0.7),
                      fontFamily: 'Poppins',
                    ),
                  ),
              ],
            ),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChatScreen(chat: chat),
            ),
          );
        },
      ),
    );
  }

  Widget _buildUserAvatar(String userId) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppTheme.primaryGreen,
          width: 2,
        ),
      ),
      child: ClipOval(
        child: CachedNetworkImage(
          imageUrl: 'https://via.placeholder.com/50x50/4CAF50/FFFFFF?text=${userId[0].toUpperCase()}',
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(
            color: AppTheme.lightGrey,
            child: Icon(
              Icons.person,
              color: AppTheme.grey,
            ),
          ),
          errorWidget: (context, url, error) => Container(
            color: AppTheme.lightGrey,
            child: Icon(
              Icons.person,
              color: AppTheme.grey,
            ),
          ),
        ),
      ),
    );
  }
} 