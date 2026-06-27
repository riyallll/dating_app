import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';

class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  final List<Map<String, dynamic>> _posts = [
    {
      'id': '1',
      'userName': 'Sophia Vance',
      'userAvatar': 'https://randomuser.me/api/portraits/women/12.jpg',
      'time': '2 hours ago',
      'caption': 'Spent the morning hiking up the canyon. The sunset view was absolutely worth the cold hike! 🌄🍂 Who wants to join next weekend?',
      'postImage': 'https://images.unsplash.com/photo-1501555088652-021faa106b9b?q=80&w=600&auto=format&fit=crop',
      'likes': 142,
      'comments': 24,
      'isLiked': false,
    },
    {
      'id': '2',
      'userName': 'Marcus Sterling',
      'userAvatar': 'https://randomuser.me/api/portraits/men/32.jpg',
      'time': '5 hours ago',
      'caption': 'Trying out a new sourdough recipe today. Smells amazing! 🍞🥖 Any baker experts here with tips on getting a better crust structure?',
      'postImage': 'https://images.unsplash.com/photo-1549931319-a545dcf3bc73?q=80&w=600&auto=format&fit=crop',
      'likes': 89,
      'comments': 12,
      'isLiked': true,
    },
    {
      'id': '3',
      'userName': 'Elena Rostova',
      'userAvatar': 'https://randomuser.me/api/portraits/women/43.jpg',
      'time': 'Yesterday',
      'caption': 'Stoked about finishing my new gallery setup! Art isn’t just what you see, but what you make others feel. 🎨✨ Open exhibition starts this Friday!',
      'postImage': 'https://images.unsplash.com/photo-1460661419201-fd4cecdf8a8b?q=80&w=600&auto=format&fit=crop',
      'likes': 256,
      'comments': 41,
      'isLiked': false,
    }
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: AppTheme.circularIconDecoration(),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
            onPressed: () => context.pop(),
          ),
        ),
        title: const Text('Community Feed'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        physics: const BouncingScrollPhysics(),
        itemCount: _posts.length,
        itemBuilder: (context, index) {
          final post = _posts[index];
          return _buildPostCard(post, index);
        },
      ),
    );
  }

  Widget _buildPostCard(Map<String, dynamic> post, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderLight, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Post Header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundImage: NetworkImage(post['userAvatar']),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post['userName'],
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      Text(
                        post['time'],
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textLight,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.more_horiz_rounded, color: AppColors.textLight),
                  onPressed: () {},
                ),
              ],
            ),
          ),

          // Caption Text
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4),
            child: Text(
              post['caption'],
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textMedium,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Attachment Image
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: CachedNetworkImage(
                imageUrl: post['postImage'],
                height: 200,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  height: 200,
                  color: Colors.grey[200],
                  child: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  height: 200,
                  color: Colors.grey[300],
                  child: const Icon(Icons.broken_image_rounded, color: Colors.grey, size: 40),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Post Actions Footer
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                // Like Action
                GestureDetector(
                  onTap: () {
                    setState(() {
                      post['isLiked'] = !post['isLiked'];
                      if (post['isLiked']) {
                        post['likes'] += 1;
                      } else {
                        post['likes'] -= 1;
                      }
                    });
                  },
                  child: Row(
                    children: [
                      Icon(
                        post['isLiked'] ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: post['isLiked'] ? AppColors.primary : AppColors.textLight,
                        size: 22,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${post['likes']}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: post['isLiked'] ? AppColors.primary : AppColors.textMedium,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),

                // Comment Action
                Row(
                  children: [
                    const Icon(
                      Icons.forum_outlined,
                      color: AppColors.textLight,
                      size: 22,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${post['comments']}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textMedium,
                      ),
                    ),
                  ],
                ),
                const Spacer(),

                // Share Button
                IconButton(
                  icon: const Icon(Icons.share_outlined, color: AppColors.textLight, size: 20),
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
