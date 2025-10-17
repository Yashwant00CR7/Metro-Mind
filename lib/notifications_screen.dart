import 'package:flutter/material.dart';
import 'services/notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final NotificationService _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: const Color(0xFF111111),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF3B82F6),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Likes'),
            Tab(text: 'Comments'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            onPressed: () {
              _notificationService.showSuccess(
                'All notifications marked as read',
                duration: const Duration(seconds: 2),
              );
            },
            tooltip: 'Mark all as read',
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _NotificationsList(type: 'all'),
          _NotificationsList(type: 'likes'),
          _NotificationsList(type: 'comments'),
        ],
      ),
    );
  }
}

class _NotificationsList extends StatelessWidget {
  final String type;

  const _NotificationsList({required this.type});

  @override
  Widget build(BuildContext context) {
    // Mock notifications data
    final notifications = _getMockNotifications(type);

    if (notifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_none, size: 64, color: Colors.grey[600]),
            const SizedBox(height: 16),
            Text(
              'No notifications yet',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: notifications.length,
      itemBuilder: (context, index) {
        final notification = notifications[index];
        return _NotificationCard(notification: notification);
      },
    );
  }

  List<Map<String, dynamic>> _getMockNotifications(String type) {
    final allNotifications = [
      {
        'type': 'like',
        'user': 'Sarah Johnson',
        'userPhoto': '',
        'message': 'liked your post',
        'time': '2h ago',
        'isRead': false,
      },
      {
        'type': 'comment',
        'user': 'Mike Chen',
        'userPhoto': '',
        'message': 'commented on your post: "Great observation!"',
        'time': '5h ago',
        'isRead': false,
      },
      {
        'type': 'like',
        'user': 'Emma Wilson',
        'userPhoto': '',
        'message': 'liked your comment',
        'time': '1d ago',
        'isRead': true,
      },
      {
        'type': 'comment',
        'user': 'John Doe',
        'userPhoto': '',
        'message': 'replied to your comment',
        'time': '2d ago',
        'isRead': true,
      },
    ];

    if (type == 'all') return allNotifications;
    return allNotifications.where((n) => n['type'] == type).toList();
  }
}

class _NotificationCard extends StatelessWidget {
  final Map<String, dynamic> notification;

  const _NotificationCard({required this.notification});

  @override
  Widget build(BuildContext context) {
    final isRead = notification['isRead'] as bool;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color:
            isRead
                ? const Color(0xFF2A2A2A)
                : const Color(0xFF2A2A2A).withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              isRead
                  ? Colors.transparent
                  : const Color(0xFF3B82F6).withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: ListTile(
        leading: Stack(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: const Color(0xFF3B82F6),
              child: Text(
                notification['user'][0].toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (!isRead)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF2A2A2A),
                      width: 2,
                    ),
                  ),
                ),
              ),
          ],
        ),
        title: RichText(
          text: TextSpan(
            style: const TextStyle(color: Colors.white, fontSize: 14),
            children: [
              TextSpan(
                text: notification['user'],
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              TextSpan(
                text: ' ${notification['message']}',
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            notification['time'],
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ),
        trailing: Icon(
          notification['type'] == 'like' ? Icons.favorite : Icons.comment,
          color:
              notification['type'] == 'like'
                  ? Colors.red
                  : const Color(0xFF3B82F6),
          size: 20,
        ),
        onTap: () {
          // Navigate to post
          final notificationService = NotificationService();
          notificationService.showInfo(
            'Opening ${notification['type'] == 'like' ? 'liked post' : 'commented post'}',
            duration: const Duration(seconds: 2),
          );
        },
      ),
    );
  }
}
