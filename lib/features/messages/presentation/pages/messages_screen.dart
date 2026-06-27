import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import 'package:dating_app/features/home/data/models/user_model.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Generate some mock active users
    final List<Map<String, dynamic>> stories = [
      {'name': 'Sophia', 'img': 'https://randomuser.me/api/portraits/women/10.jpg', 'isOnline': true},
      {'name': 'Emma', 'img': 'https://randomuser.me/api/portraits/women/11.jpg', 'isOnline': true},
      {'name': 'Liam', 'img': 'https://randomuser.me/api/portraits/men/12.jpg', 'isOnline': true},
      {'name': 'Olivia', 'img': 'https://randomuser.me/api/portraits/women/13.jpg', 'isOnline': false},
      {'name': 'Ethan', 'img': 'https://randomuser.me/api/portraits/men/14.jpg', 'isOnline': true},
      {'name': 'Ava', 'img': 'https://randomuser.me/api/portraits/women/15.jpg', 'isOnline': false},
    ];

    // Generate some mock chat threads
    final List<Map<String, dynamic>> chats = [
      {
        'id': '1',
        'firstName': 'Sophia',
        'lastName': 'Vance',
        'gender': 'female',
        'img': 'https://randomuser.me/api/portraits/women/10.jpg',
        'lastMsg': 'That sounds like a plan! Let’s meet at 7.',
        'time': '12:45 PM',
        'unread': 2,
        'isTyping': true,
        'profession': 'UX Architect',
      },
      {
        'id': '2',
        'firstName': 'Emma',
        'lastName': 'Watson',
        'gender': 'female',
        'img': 'https://randomuser.me/api/portraits/women/11.jpg',
        'lastMsg': 'Hey! Did you check out the new concert next week?',
        'time': '10:30 AM',
        'unread': 0,
        'isTyping': false,
        'profession': 'Art Director',
      },
      {
        'id': '3',
        'firstName': 'Liam',
        'lastName': 'Neeson',
        'gender': 'male',
        'img': 'https://randomuser.me/api/portraits/men/12.jpg',
        'lastMsg': 'Haha, definitely! Talk to you later.',
        'time': 'Yesterday',
        'unread': 0,
        'isTyping': false,
        'profession': 'Actor',
      },
      {
        'id': '4',
        'firstName': 'Olivia',
        'lastName': 'Rodrigo',
        'gender': 'female',
        'img': 'https://randomuser.me/api/portraits/women/13.jpg',
        'lastMsg': 'Are you free for coffee this evening?',
        'time': '2 days ago',
        'unread': 0,
        'isTyping': false,
        'profession': 'Songwriter',
      }
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Text(
                'Messages',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                  letterSpacing: -0.5,
                ),
              ),
            ),

            // Search Field
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderLight, width: 1.2),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: const TextField(
                  decoration: InputDecoration(
                    hintText: 'Search chats or matches...',
                    hintStyle: TextStyle(color: AppColors.textLight, fontSize: 14),
                    prefixIcon: Icon(Icons.search_rounded, color: AppColors.textLight, size: 20),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Stories Row Header
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Online Matches',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark),
              ),
            ),
            const SizedBox(height: 10),

            // Horizontal Stories list
            SizedBox(
              height: 90,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: stories.length,
                itemBuilder: (context, index) {
                  final story = stories[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.primary, width: 2),
                              ),
                              child: CircleAvatar(
                                radius: 24,
                                backgroundImage: CachedNetworkImageProvider(story['img']!),
                              ),
                            ),
                            if (story['isOnline']!)
                              Positioned(
                                right: 2,
                                bottom: 2,
                                child: Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: AppColors.onlineDot,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 2),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          story['name']!,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textDark),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),

            // Chats Header
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: Text(
                'Recent Conversations',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark),
              ),
            ),
            const SizedBox(height: 8),

            // Recent chats list
            Expanded(
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: chats.length,
                itemBuilder: (context, index) {
                  final ch = chats[index];
                  // Map to UserModel placeholder for navigation compatibility
                  final user = UserModel(
                    id: ch['id'],
                    title: 'Ms.',
                    firstName: ch['firstName'],
                    lastName: ch['lastName'],
                    gender: ch['gender'],
                    email: '',
                    age: 24,
                    birthDate: '',
                    phone: '',
                    city: 'Paris',
                    state: '',
                    country: 'France',
                    pictureLarge: ch['img'],
                    pictureMedium: ch['img'],
                    pictureThumbnail: ch['img'],
                    matchPercentage: 90,
                    trustPercentage: 95,
                    replyTime: 'Replies in 5 min',
                    distance: '1.2 km',
                    profession: ch['profession'],
                    height: '168 cm',
                    relationshipGoal: 'Long-term relationship',
                    religion: 'Spiritual',
                    languages: const ['English'],
                    interests: const ['Music', 'Fitness'],
                    lifestyle: const {},
                    bio: 'Hey there! I am using this app.',
                    isVerified: true,
                    isOnline: true,
                  );

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.borderLight, width: 1.2),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.shadow,
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      leading: Stack(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundImage: CachedNetworkImageProvider(ch['img']),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: AppColors.onlineDot,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                            ),
                          ),
                        ],
                      ),
                      title: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${ch['firstName']} ${ch['lastName']}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textDark),
                          ),
                          Text(
                            ch['time'],
                            style: const TextStyle(color: AppColors.textLight, fontSize: 11),
                          ),
                        ],
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                ch['isTyping'] ? 'Typing...' : ch['lastMsg'],
                                style: TextStyle(
                                  fontSize: 13,
                                  color: ch['isTyping']
                                      ? AppColors.primary
                                      : (ch['unread'] > 0 ? AppColors.textDark : AppColors.textMedium),
                                  fontWeight: (ch['unread'] > 0 || ch['isTyping']) ? FontWeight.bold : FontWeight.normal,
                                  fontStyle: ch['isTyping'] ? FontStyle.italic : FontStyle.normal,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (ch['unread'] > 0)
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                                child: Text(
                                  '${ch['unread']}',
                                  style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              ),
                          ],
                        ),
                      ),
                      onTap: () {
                        context.push('/chat', extra: {'user': user});
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
