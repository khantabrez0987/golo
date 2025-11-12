import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/content.dart';
import '../providers/content_provider.dart';

class ScheduledPostsScreen extends StatelessWidget {
  const ScheduledPostsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scheduled Posts'),
        elevation: 0,
      ),
      body: Consumer<ContentProvider>(
        builder: (context, provider, _) {
          final posts = provider.scheduledPosts;
          
          if (posts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.schedule_outlined,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No scheduled posts',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Schedule your content to post automatically',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            );
          }

          final upcoming = posts
              .where((p) => !p.isPosted && p.scheduledTime.isAfter(DateTime.now()))
              .toList()
            ..sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));

          final past = posts
              .where((p) => p.isPosted || p.scheduledTime.isBefore(DateTime.now()))
              .toList()
            ..sort((a, b) => b.scheduledTime.compareTo(a.scheduledTime));

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (upcoming.isNotEmpty) ...[
                Text(
                  'Upcoming',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                ...upcoming.map((post) => _ScheduledPostCard(post: post)),
                const SizedBox(height: 24),
              ],
              if (past.isNotEmpty) ...[
                Text(
                  'Past',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                ...past.map((post) => _ScheduledPostCard(post: post)),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ScheduledPostCard extends StatelessWidget {
  final ScheduledPost post;

  const _ScheduledPostCard({required this.post});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ContentProvider>(context, listen: false);
    final isPast = post.isPosted || post.scheduledTime.isBefore(DateTime.now());
    final timeUntil = post.scheduledTime.difference(DateTime.now());

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: isPast ? Colors.grey.shade100 : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      isPast ? Icons.check_circle : Icons.schedule,
                      color: isPast ? Colors.green : Colors.blue,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isPast
                          ? 'Posted'
                          : _formatTimeUntil(timeUntil),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isPast ? Colors.green : Colors.blue,
                      ),
                    ),
                  ],
                ),
                if (!isPast)
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Delete Scheduled Post'),
                          content: const Text(
                            'Are you sure you want to delete this scheduled post?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () {
                                provider.deleteScheduledPost(post.id);
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Scheduled post deleted'),
                                  ),
                                );
                              },
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              post.content.text,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 4),
                Text(
                  DateFormat('MMM dd, yyyy • hh:mm a').format(post.scheduledTime),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: post.platforms.map((platform) {
                return Chip(
                  avatar: Text(platform.icon),
                  label: Text(platform.name),
                  padding: EdgeInsets.zero,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                );
              }).toList(),
            ),
            if (post.postedAt != null) ...[
              const SizedBox(height: 8),
              Text(
                'Posted: ${DateFormat('MMM dd, yyyy • hh:mm a').format(post.postedAt!)}',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade500,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatTimeUntil(Duration duration) {
    if (duration.isNegative) return 'Past due';
    
    if (duration.inDays > 0) {
      return 'In ${duration.inDays}d ${duration.inHours % 24}h';
    } else if (duration.inHours > 0) {
      return 'In ${duration.inHours}h ${duration.inMinutes % 60}m';
    } else {
      return 'In ${duration.inMinutes}m';
    }
  }
}

