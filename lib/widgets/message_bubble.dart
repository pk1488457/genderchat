import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/message.dart';

class MessageBubble extends StatelessWidget {
  final Message message;
  final bool isMe;
  final String? userName; // Add this to double-check

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.userName,
  });

  @override
  Widget build(BuildContext context) {
    // Double check with userName if provided
    final shouldBeRight = userName != null
        ? message.senderName == userName
        : isMe;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
        shouldBeRight ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Left side - Other person's avatar
          if (!shouldBeRight) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.grey[700],
              child: Text(
                message.senderName.isNotEmpty
                    ? message.senderName[0].toUpperCase()
                    : '?',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],

          // Message content
          Flexible(
            child: Column(
              crossAxisAlignment:
              shouldBeRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                // Show sender name for other people
                if (!shouldBeRight)
                  Padding(
                    padding: const EdgeInsets.only(left: 12, bottom: 4),
                    child: Text(
                      message.senderName,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[400],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                // Message bubble
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: shouldBeRight
                        ? const Color(0xFF3B82F6) // Blue for MY messages
                        : Theme.of(context).colorScheme.surface, // Gray for OTHERS
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: shouldBeRight ? const Radius.circular(16) : Radius.zero,
                      bottomRight: shouldBeRight ? Radius.zero : const Radius.circular(16),
                    ),
                    border: shouldBeRight
                        ? null
                        : Border.all(color: Colors.grey[800]!),
                  ),
                  child: Text(
                    message.content,
                    style: TextStyle(
                      color: shouldBeRight ? Colors.white : Colors.grey[200],
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ),

                // Timestamp
                Padding(
                  padding: const EdgeInsets.only(top: 4, left: 12, right: 12),
                  child: Text(
                    DateFormat('h:mm a').format(message.timestamp),
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Right side - My avatar
          if (shouldBeRight) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: const Color(0xFF3B82F6),
              child: const Icon(
                Icons.person,
                size: 16,
                color: Colors.white,
              ),
            ),
          ],
        ],
      ),
    );
  }
}