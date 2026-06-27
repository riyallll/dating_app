import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';

class ComplimentIdeasScreen extends StatefulWidget {
  const ComplimentIdeasScreen({super.key});

  @override
  State<ComplimentIdeasScreen> createState() => _ComplimentIdeasScreenState();
}

class _ComplimentIdeasScreenState extends State<ComplimentIdeasScreen> {
  String _selectedCategory = 'Sweet';

  final List<String> _categories = ['Sweet', 'Playful', 'Admiring', 'Flirty'];

  final Map<String, List<String>> _compliments = {
    'Sweet': [
      'Your smile is absolutely contagious 😊',
      'You have the kind of warmth that makes people feel at home.',
      'There’s something genuinely lovely about your energy.',
      'I could probably talk to you for hours and never get bored.',
      'You seem like the kind of person who makes ordinary days better.',
    ],
    'Playful': [
      'Are you a professional photographer? Because these profile angles are elite! 📸',
      'I bet I can out-cook you, but I’m willing to let you prove me wrong over coffee.',
      'Your bio says you love adventure... does that include arguing about where to eat? 🍕',
      'Let’s skip the small talk: what is your absolute worst dad joke?',
    ],
    'Admiring': [
      'Your passion for interior architecture is so inspiring. Tell me more about your projects!',
      'I really admire your dedication to fitness. How do you stay so consistent? 💪',
      'You speak three languages? That is amazing! Which one is your favorite to speak?',
      'Your artistic taste is phenomenal. Let’s visit a local art gallery sometime.',
    ],
    'Flirty': [
      'Not gonna lie, your smile stopped my scroll 😍',
      'You’re trouble, I can already tell — the good kind.',
      'If you’re as fun in person as your profile, I’m in.',
      'I think we’d make a dangerously good team ☕➡️🍷',
      'You’ve got a vibe I can’t quite look away from.',
      'Coffee, you, and good conversation — when’s our first date? ☕✨',
    ],
  };

  String? _selectedComplimentText;

  @override
  Widget build(BuildContext context) {
    final activeCompliments = _compliments[_selectedCategory] ?? [];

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
        title: const Text('Compliment Ideas'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          // Category chips
          SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = category == _selectedCategory;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedCategory = category;
                      // Clear selection when category changes
                      _selectedComplimentText = null;
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: isSelected ? Colors.transparent : AppColors.borderLight,
                        width: 1.2,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              )
                            ]
                          : const [
                              BoxShadow(
                                color: AppColors.shadow,
                                blurRadius: 6,
                                offset: Offset(0, 2),
                              )
                            ],
                    ),
                    child: Text(
                      category,
                      style: TextStyle(
                        color: isSelected ? Colors.white : AppColors.textDark,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),

          // Cards list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              physics: const BouncingScrollPhysics(),
              itemCount: activeCompliments.length,
              itemBuilder: (context, index) {
                final complimentText = activeCompliments[index];
                final isSelected = _selectedComplimentText == complimentText;
                return GestureDetector(
                  onTap: () async {
                    setState(() {
                      _selectedComplimentText = complimentText;
                    });
                    
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Compliment added ✨'),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: Colors.black87,
                        duration: Duration(milliseconds: 700),
                      ),
                    );

                    await Future.delayed(const Duration(milliseconds: 800));
                    if (context.mounted) {
                      Navigator.pop(context, complimentText);
                    }
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.borderLight, 
                        width: isSelected ? 2.0 : 1.2,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.shadow,
                          blurRadius: 15,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            complimentText,
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppColors.textDark,
                              fontWeight: FontWeight.w500,
                              height: 1.4,
                            ),
                          ),
                        ),
                        if (isSelected) ...[
                          const SizedBox(width: 12),
                          Container(
                            width: 22,
                            height: 22,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
