import 'package:flutter/material.dart';
import 'widgets/skeleton_loader.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Add initial message
    _messages.add(
      ChatMessage(
        text: "Why there is a heavy traffic at Brigade Road at 6pm ?",
        isUser: true,
        timestamp: DateTime.now(),
      ),
    );
    _messages.add(
      ChatMessage(
        text:
            "At Brigade Road around 6 PM, heavy traffic was likely due to a combination of peak hour congestion and a live event (or specific incident)\n\nPeak Hour Congestion: 6 PM falls within the typical evening rush hour in that area, which consistently sees high vehicle density.\n\nSpecific Incident/Event: Our system detected reports of increased pedestrian activity and a large gathering which contributed to lane blockages and slower movement.\n\nWe also observed a slight increase in ride-share demand and taxi activity at that time. For real-time updates on current traffic, you can check the live map overlay",
        isUser: false,
        timestamp: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Colors.white,
            size: screenWidth * 0.06,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Metro Mind.',
          style: TextStyle(
            color: Colors.white,
            fontSize: screenWidth * 0.05,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            flex: 9,
            child: RefreshIndicator(
              onRefresh: _refreshMessages,
              color: const Color(0xFF3B82F6),
              backgroundColor: const Color(0xFF374151),
              child:
                  _isLoading
                      ? _buildSkeletonLoader()
                      : ListView.builder(
                        padding: EdgeInsets.all(screenWidth * 0.04),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          return _buildMessageBubble(_messages[index]);
                        },
                      ),
            ),
          ),
          Flexible(flex: 1, child: _buildMessageInput()),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      margin: EdgeInsets.only(bottom: screenHeight * 0.02),
      child: Column(
        crossAxisAlignment:
            message.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: BoxConstraints(maxWidth: screenWidth * 0.8),
            padding: EdgeInsets.all(screenWidth * 0.04),
            decoration: BoxDecoration(
              color:
                  message.isUser
                      ? const Color(0xFF3B82F6)
                      : const Color(0xFF374151),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              message.text,
              style: TextStyle(
                color: Colors.white,
                fontSize: screenWidth * 0.04,
                height: 1.4,
              ),
            ),
          ),
          if (!message.isUser) ...[
            SizedBox(height: screenHeight * 0.015),
            Wrap(
              spacing: screenWidth * 0.03,
              runSpacing: screenHeight * 0.01,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.03,
                    vertical: screenHeight * 0.008,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF374151),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_on,
                        size: screenWidth * 0.04,
                        color: const Color(0xFF3B82F6),
                      ),
                      SizedBox(width: screenWidth * 0.01),
                      Text(
                        'View here',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: screenWidth * 0.035,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.03,
                    vertical: screenHeight * 0.008,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF374151),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: screenWidth * 0.02,
                        height: screenWidth * 0.02,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.015),
                      Text(
                        'People feel bad 87%',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: screenWidth * 0.035,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        border: Border(top: BorderSide(color: Color(0xFF374151), width: 1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.04,
                vertical: screenHeight * 0.015,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF374151),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFF4B5563)),
              ),
              child: TextField(
                controller: _messageController,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: screenWidth * 0.04,
                ),
                decoration: InputDecoration(
                  hintText: 'ask anything..',
                  hintStyle: TextStyle(
                    color: const Color(0xFF9CA3AF),
                    fontSize: screenWidth * 0.04,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
                onSubmitted: _sendMessage,
              ),
            ),
          ),
          SizedBox(width: screenWidth * 0.03),
          Container(
            decoration: const BoxDecoration(
              color: Color(0xFF3B82F6),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: Icon(
                Icons.send,
                color: Colors.white,
                size: screenWidth * 0.05,
              ),
              onPressed: () => _sendMessage(_messageController.text),
            ),
          ),
        ],
      ),
    );
  }

  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add(
        ChatMessage(text: text.trim(), isUser: true, timestamp: DateTime.now()),
      );
    });

    _messageController.clear();

    // Simulate AI response after a delay
    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        _messages.add(
          ChatMessage(
            text:
                "I'm processing your question about Metro Mind. Let me help you with that information.",
            isUser: false,
            timestamp: DateTime.now(),
          ),
        );
      });
    });
  }

  Future<void> _refreshMessages() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    // Add a new message to simulate refresh
    setState(() {
      _messages.insert(
        0,
        ChatMessage(
          text:
              "Here's an updated traffic report for your area. Current conditions show improved flow on major routes.",
          isUser: false,
          timestamp: DateTime.now(),
        ),
      );
      _isLoading = false;
    });
  }

  Widget _buildSkeletonLoader() {
    return ListView.builder(
      padding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.04),
      itemCount: 5,
      itemBuilder: (context, index) {
        return MessageSkeleton(isUser: index % 2 == 0);
      },
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}
