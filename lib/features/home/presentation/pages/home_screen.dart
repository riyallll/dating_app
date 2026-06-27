import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../widgets/badge_widgets.dart';
import '../../../../widgets/rose_button.dart';
import '../../../../widgets/shimmer_loading.dart';
import '../../data/models/user_model.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_state.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late HomeBloc _homeBloc;
  final CardSwiperController _swiperController = CardSwiperController();
  final Map<String, String> _sentCompliments = {};

  @override
  void initState() {
    super.initState();
    _homeBloc = sl<HomeBloc>()..add(const LoadUsers());
  }

  @override
  void dispose() {
    _swiperController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => _homeBloc,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: _buildAppBar(context),
        body: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            _homeBloc.add(const RefreshUsers());
          },
          child: BlocBuilder<HomeBloc, HomeState>(
            builder: (context, state) {
              if (state is HomeLoading) {
                return const HomeCardShimmer();
              } else if (state is HomeLoaded) {
                final apiUsers = state.users;
                if (apiUsers.isEmpty) {
                  return _buildEmptyState();
                }
                final List<UserModel> users = [
                  _getShraddhaUserModel(),
                  ...apiUsers.where((u) => u.id != 'shraddha-21'),
                ];
                return _buildCardStack(users);
              } else if (state is HomeError) {
                return _buildErrorState(state.message);
              }
              return const Center(
                child: Text('Pull down to load dating profiles'),
              );
            },
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      leading: Padding(
        padding: const EdgeInsets.only(left: 16),
        child: Center(
          child: Container(
            width: 40,
            height: 40,
            decoration: AppTheme.circularIconDecoration(),
            child: IconButton(
              icon: const Icon(
                Icons.menu_rounded,
                size: 20,
                color: AppColors.textDark,
              ),
              onPressed: () {
                // Navigate to Timeline/Feed
                context.push('/timeline');
              },
            ),
          ),
        ),
      ),
      title: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.borderLight, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            const Text(
              'Daily 25',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
      actions: [
        _buildAppBarAction(
          Icons.offline_bolt_rounded,
          color: const Color(0xFFFF9500),
          onTap: () {
            // Show Energy Balance
            _showEnergySheet(context);
          },
        ),
        const SizedBox(width: 8),
        _buildAppBarAction(
          Icons.tune_rounded,
          onTap: () {
            // Filters Bottom Sheet
            _showFilterSheet(context);
          },
        ),
        const SizedBox(width: 8),
        _buildAppBarAction(
          Icons.notifications_none_rounded,
          onTap: () {
            context.push('/notifications');
          },
        ),
        const SizedBox(width: 16),
      ],
    );
  }

  Widget _buildAppBarAction(
    IconData icon, {
    Color? color,
    VoidCallback? onTap,
  }) {
    return Container(
      width: 40,
      height: 40,
      decoration: AppTheme.circularIconDecoration(),
      child: Center(
        child: IconButton(
          icon: Icon(icon, size: 20, color: color ?? AppColors.textDark),
          onPressed: onTap,
        ),
      ),
    );
  }

  Widget _buildCardStack(List<UserModel> users) {
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: CardSwiper(
              controller: _swiperController,
              cardsCount: users.length,
              numberOfCardsDisplayed: 3,
              scale: 0.9,
              backCardOffset: const Offset(0, 0),
              cardBuilder: (context, index, percentX, percentY) {
                final user = users[index];
                return _buildProfileCard(user);
              },
              onSwipe: (previousIndex, currentIndex, direction) {
                // Return true to execute swipe (restrict to horizontal in business logic if needed)
                if (direction == CardSwiperDirection.left ||
                    direction == CardSwiperDirection.right ||
                    direction == CardSwiperDirection.top) {
                  return true;
                }
                return false;
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildProfileCard(UserModel user) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardHeight = constraints.maxHeight;
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 30,
                spreadRadius: -5,
                offset: const Offset(0, 15),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Top Image Stack
                  SizedBox(
                    height: cardHeight,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Image
                        Hero(
                          tag: 'user-image-${user.id}',
                          child: CachedNetworkImage(
                            imageUrl: user.pictureLarge,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: Colors.grey[200],
                              child: const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: Colors.grey[300],
                              child: const Icon(
                                Icons.person_rounded,
                                size: 80,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),

                        // Dark gradient overlay
                        Positioned.fill(
                          child: Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  Colors.transparent,
                                  Color(0x33000000),
                                  Color(0xCC000000),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                stops: [0.0, 0.4, 0.65, 1.0],
                              ),
                            ),
                          ),
                        ),

                        // Top Buttons Overlay (Rewind & More Options)
                        Positioned(
                          top: 20,
                          left: 20,
                          child: Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.15),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              icon: const Icon(
                                Icons.replay_rounded,
                                color: Colors.black87,
                                size: 22,
                              ),
                              onPressed: () {
                                _swiperController.undo();
                              },
                            ),
                          ),
                        ),
                        Positioned(
                          top: 20,
                          right: 20,
                          child: Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.15),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              icon: const Icon(
                                Icons.more_vert_rounded,
                                color: Colors.black87,
                                size: 22,
                              ),
                              onPressed: () {
                                _showMoreOptions(context, user);
                              },
                            ),
                          ),
                        ),

                        // Bottom details container (Overlay directly on dark gradient)
                        Positioned(
                          bottom: 24,
                          left: 20,
                          right: 86, // leave space for Rose button
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Reply indicator & Badges
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.2,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.timer_outlined,
                                          color: Colors.white,
                                          size: 12,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          user.replyTime,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  MatchBadge(percentage: user.matchPercentage),
                                  TrustBadge(score: user.trustPercentage),
                                ],
                              ),
                              const SizedBox(height: 12),

                              // Name, Age, Verification
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${user.fullName}, ${user.age}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: -0.5,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (user.isVerified) ...[
                                    const SizedBox(width: 6),
                                    const Icon(
                                      Icons.verified_rounded,
                                      color: Color(0xFF007AFF), // iOS blue
                                      size: 22,
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 6),

                              // Location & Distance
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_rounded,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      '${user.city} • ${user.distance}',
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.9,
                                        ),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              // Profession, Height, Goal
                              SizedBox(
                                height: 50,
                                child: Column(
                                  children: [
                                    _buildProfileStatIcon(
                                      Icons.work_outline_rounded,
                                      user.profession,
                                    ),
                                    const SizedBox(width: 12),
                                    _buildProfileStatIcon(
                                      Icons.height_rounded,
                                      user.height,
                                    ),
                                    const SizedBox(width: 12),
                                    _buildProfileStatIcon(
                                      Icons.favorite,
                                      user.relationshipGoal,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Floating Rose Button in bottom right
                        Positioned(
                          bottom: 24,
                          right: 20,
                          child: RoseButton(
                            onTap: () {
                              _showComplimentSheet(context, user);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 2. Beige Detail Section
                  _buildCardDetailsSection(context, user),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileStatIcon(IconData icon, String text) {
    return Expanded(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white70, size: 14),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_border_rounded,
              size: 64,
              color: AppColors.primary.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            const Text(
              'No Profiles Nearby',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'We couldn\'t find any more matches. Pull down to search for new users!',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textLight, fontSize: 14),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => _homeBloc.add(const RefreshUsers()),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text('Refresh'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 16),
            const Text(
              'Failed to Load Profiles',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textLight, fontSize: 14),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => _homeBloc.add(const LoadUsers()),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  void _showComplimentSheet(
    BuildContext context,
    UserModel user, {
    String target = 'Prompt',
  }) {
    // Show Compliment Bottom Sheet
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _buildComplimentBottomSheet(
          context,
          user,
          target: target,
          onSent: (text) {
            setState(() {
              _sentCompliments[user.id] = text;
            });
          },
        );
      },
    );
  }

  void _showEnergySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              const Icon(
                Icons.offline_bolt_rounded,
                size: 48,
                color: Color(0xFFFF9500),
              ),
              const SizedBox(height: 12),
              const Text(
                'Energy Balance',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Use Energy to send rose compliments and boost your profile match visibility.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textLight),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Current Energy',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      '150 Watts',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Top Up Energy'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Discovery Filters',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Age Range',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              RangeSlider(
                values: const RangeValues(20, 35),
                min: 18,
                max: 50,
                activeColor: AppColors.primary,
                inactiveColor: AppColors.border,
                labels: const RangeLabels('20', '35'),
                onChanged: (val) {},
              ),
              const SizedBox(height: 16),
              const Text(
                'Maximum Distance',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Slider(
                value: 12,
                min: 1,
                max: 50,
                activeColor: AppColors.primary,
                inactiveColor: AppColors.border,
                label: '12 km',
                onChanged: (val) {},
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Apply Filters'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildComplimentBottomSheet(
    BuildContext context,
    UserModel user, {
    String target = 'Prompt',
    required Function(String) onSent,
  }) {
    final controller = TextEditingController();

    return StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Header Caption
                  Text(
                    'COMPLIMENTING',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Colors.grey[500],
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    target,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Capsules Row
                  Row(
                    children: [
                      _buildCapsule(
                        Icons.chat_bubble_outline_rounded,
                        '3 comments',
                      ),
                      const SizedBox(width: 8),
                      _buildCapsule(
                        Icons.favorite_rounded,
                        '2 roses',
                        iconColor: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      _buildCapsule(
                        Icons.monetization_on_rounded,
                        '5,258 balance',
                        iconColor: const Color(0xFFFF9500),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Custom Input Box with "💡 Try" button
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F2F7), // iOS light grey
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: controller,
                          maxLines: 3,
                          maxLength: 140,
                          decoration: const InputDecoration(
                            hintText: 'Write a sweet compliment...',
                            hintStyle: TextStyle(
                              fontSize: 14,
                              color: AppColors.textLight,
                            ),
                            border: InputBorder.none,
                            counterText: '',
                          ),
                          onChanged: (val) {
                            setState(() {});
                          },
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '${controller.text.length}/140',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[500],
                              ),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () async {
                                final router = GoRouter.of(context);
                                // Push and wait for result
                                final result = await router.push(
                                  '/compliment-ideas',
                                );
                                if (result is String) {
                                  controller.text = result;
                                  setState(() {});
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.05,
                                      ),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Row(
                                  children: [
                                    Text(
                                      '💡 Try',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Gift Selector Row
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '🌹 Rose',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                              SizedBox(width: 6),
                              Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.primary,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF2F2F7),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.transparent),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '🎁 Select Gift',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Main Send Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        final text = controller.text.trim();
                        final router = GoRouter.of(context);

                        // Close bottom sheet
                        Navigator.pop(context);

                        // Invoke callback
                        final complimentText = text.isNotEmpty
                            ? text
                            : 'Hi! Sent you a rose 🌹';
                        onSent(complimentText);

                        // Show premium Toast
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              '🌹 Rose + 💬 Comment sent! ✨ Opening chat...',
                            ),
                            backgroundColor: Colors.black87,
                            behavior: SnackBarBehavior.floating,
                            duration: Duration(seconds: 2),
                          ),
                        );

                        // Redirect to Chat Screen after short delay
                        Future.delayed(const Duration(milliseconds: 500), () {
                          router.push(
                            '/chat',
                            extra: {
                              'user': user,
                              'initialCompliment': complimentText,
                            },
                          );
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Send 🌹 + 💬',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCapsule(IconData icon, String label, {Color? iconColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: iconColor ?? Colors.grey[600]),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  void _showMoreOptions(BuildContext context, UserModel user) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.share_rounded,
                    color: AppColors.textDark,
                  ),
                  title: Text(
                    'Share ${user.firstName}\'s profile',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Profile link copied to clipboard!'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.block_flipped,
                    color: Colors.redAccent,
                  ),
                  title: const Text(
                    'Block profile',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.redAccent,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${user.firstName} blocked.'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.flag_rounded,
                    color: Colors.redAccent,
                  ),
                  title: const Text(
                    'Report profile',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.redAccent,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${user.firstName} reported.'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<String> _getSecondaryImages(UserModel user) {
    final seed = user.firstName.hashCode + user.age;
    final random = Random(seed);

    final womenPhotos = [
      '1524504388940-b1c1722653e1', // woman portrait
      '1534528741775-53994a69daeb', // woman smiling
      '1517841905240-472988babdf9', // woman outdoors
      '1544005313-94ddf0286df2', // woman specs
      '1494790108377-be9c29b29330', // woman happy
      '1488426862026-3ee34a7d66df', // woman stripe
      '1529626455594-4ff0802cfb7e', // woman fashion
    ];

    final menPhotos = [
      '1500648767791-00dcc994a43e', // man portrait
      '1506794778202-cad84cf45f1d', // man profile
      '1507003211169-0a1dd7228f2d', // man smiling
      '1539571696357-5a69c17a67c6', // man street
      '1492562080023-ab3db95bfbce', // man happy
      '1522075469751-3a6694fb2f61', // man office
      '1501196354995-cbb51c65aaea', // man beach
    ];

    final pool = user.gender.toLowerCase() == 'male' ? menPhotos : womenPhotos;

    // Pick two unique images
    final idx1 = random.nextInt(pool.length);
    var idx2 = random.nextInt(pool.length);
    if (idx1 == idx2) {
      idx2 = (idx2 + 1) % pool.length;
    }
    final p1 = pool[idx1];
    final p2 = pool[idx2];

    return [
      'https://images.unsplash.com/photo-$p1?q=80&w=400&auto=format&fit=crop',
      'https://images.unsplash.com/photo-$p2?q=80&w=400&auto=format&fit=crop',
    ];
  }

  Map<String, String> _getPrompts(UserModel user) {
    final seed = user.firstName.hashCode + user.age;
    final random = Random(seed);

    final prompts1 = [
      'The way to win me over is...',
      'My simple pleasures...',
      'Most spontaneous thing I’ve done...',
      'A random fact I love is...',
      'Let’s debate this topic...',
    ];

    final answers1 = [
      'A good book rec and a strong chai opinion. 📚☕',
      'Roadside chai after a long trek, no signal, good company.',
      'Booking a flight to Paris 3 hours before departure. ✈️',
      'Bananas are curved because they grow towards the sun! 🍌',
      'Pineapple absolutely belongs on pizza. Fight me! 🍕',
    ];

    final prompts2 = [
      'Her big dream...',
      'I value most in a partner...',
      'My ideal first date includes...',
      'We’ll get along if you...',
    ];

    final answers2 = [
      'Launch her own sustainable fashion label made with heart. 👗🌿',
      'Emotional maturity, ambition, and a great sense of humor. ❤️',
      'A quiet walk in the park followed by a cozy jazz concert.',
      'You can debate me for an hour and still want dessert after.',
    ];

    final idx1 = random.nextInt(prompts1.length);
    final idx2 = random.nextInt(prompts2.length);

    return {
      'prompt1': prompts1[idx1],
      'answer1': answers1[idx1],
      'prompt2': prompts2[idx2],
      'answer2': answers2[idx2],
    };
  }

  Map<String, String> _getBasics(UserModel user) {
    final seed = user.firstName.hashCode + user.age;
    final random = Random(seed);

    final loveLanguages = [
      'Compliment',
      'Quality Time',
      'Acts of Service',
      'Physical Touch',
      'Receiving Gifts',
    ];
    final zodiacs = [
      'Aries',
      'Taurus',
      'Gemini',
      'Cancer',
      'Leo',
      'Virgo',
      'Libra',
      'Scorpio',
      'Sagittarius',
      'Capricorn',
      'Aquarius',
      'Pisces',
    ];
    final tongues = [
      'Marathi',
      'Hindi',
      'English',
      'French',
      'Spanish',
      'German',
    ];
    final commStyles = [
      'Phone calls over texts',
      'Texts over calls',
      'FaceTime sessions',
      'Video voice notes',
    ];
    final ambitions = [
      'HIGHLY DRIVEN',
      'MODERATELY DRIVEN',
      'BALANCED & CALM',
      'LAID BACK',
    ];
    final schools = [
      'NIFT Pune',
      'Stanford University',
      'LSE London',
      'IIT Bombay',
      'University of Paris',
      'Harvard University',
    ];
    final smokings = ['Non-smoker', 'Social smoker', 'Regular smoker'];
    final fitnesses = [
      'Gym 4x/week',
      'Gym 2x/week',
      'Active runner',
      'Home workouts',
    ];
    final travels = [
      '4-5 trips/year',
      '1-2 trips/year',
      'Backpacker style',
      'Weekend explorer',
    ];
    final petsList = ['Cat parent', 'Dog parent', 'Pet lover', 'None'];
    final sleepStyles = [
      'Night Owl',
      'Early Bird',
      'Deep Sleeper',
      'Nap Queen',
    ];

    return {
      'loveLanguage': loveLanguages[random.nextInt(loveLanguages.length)],
      'zodiac': zodiacs[random.nextInt(zodiacs.length)],
      'tongue': tongues[random.nextInt(tongues.length)],
      'commStyle': commStyles[random.nextInt(commStyles.length)],
      'ambition': ambitions[random.nextInt(ambitions.length)],
      'school': schools[random.nextInt(schools.length)],
      'smoking': smokings[random.nextInt(smokings.length)],
      'fitness': fitnesses[random.nextInt(fitnesses.length)],
      'travel': travels[random.nextInt(travels.length)],
      'pets': petsList[random.nextInt(petsList.length)],
      'sleep': sleepStyles[random.nextInt(sleepStyles.length)],
    };
  }

  Widget _buildCardDetailsSection(BuildContext context, UserModel user) {
    final basics = _getBasics(user);
    final prompts = _getPrompts(user);
    final secImages = _getSecondaryImages(user);

    return Container(
      color: const Color(0xFFF6F3ED), // premium beige
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_sentCompliments.containsKey(user.id)) ...[
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: const Color(0xFFFDE8E9),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Text('🌹', style: TextStyle(fontSize: 18)),
                      SizedBox(width: 8),
                      Text(
                        'Rose & Compliment Sent',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '"${_sentCompliments[user.id]}"',
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
          // 1. Badges Row
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildDetailBadge(
                'Match',
                '${user.matchPercentage}% Match',
                const Color(0xFF007AFF),
              ),
              _buildDetailBadge(
                'Trust',
                '${user.trustPercentage}% Trust',
                const Color(0xFF34C759),
              ),
              _buildDetailBadge(
                'Reply',
                user.replyTime,
                const Color(0xFFFF9500),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // 2. ABOUT Section
          const Text(
            'ABOUT',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 10),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 44.0),
                child: Text(
                  user.bio,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.textDark,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Positioned(
                bottom: -4,
                right: 0,
                child: MiniRoseButton(
                  onTap: () =>
                      _showComplimentSheet(context, user, target: 'About'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // 3. THE BASICS Card
          const Text(
            'THE BASICS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              children: [
                _buildBasicRow(
                  Icons.cake_outlined,
                  'Age',
                  '${user.age} years old',
                  '19 Feb ${DateTime.now().year - user.age}',
                ),
                _buildDivider(),
                _buildBasicRow(
                  Icons.height_rounded,
                  'Height',
                  '${user.height} (165 cm)',
                  null,
                ),
                _buildDivider(),
                _buildBasicRow(
                  Icons.home_outlined,
                  'Lives in',
                  user.city,
                  'Pune, Maharashtra',
                ),
                _buildDivider(),
                _buildBasicRow(
                  Icons.favorite_border_rounded,
                  'Love language',
                  '${basics['loveLanguage']}',
                  'Words of affirmation',
                ),
                _buildDivider(),
                _buildBasicRow(
                  Icons.self_improvement_rounded,
                  'Religion',
                  user.religion,
                  'Hindu-Marathi',
                ),
                _buildDivider(),
                _buildBasicRow(
                  Icons.people_outline_rounded,
                  'Interested in',
                  'Women - Dating',
                  null,
                ),
                _buildDivider(),
                _buildBasicRow(
                  Icons.wb_sunny_outlined,
                  'Zodiac',
                  '${basics['zodiac']}',
                  'Loyal • Passionate • Intuitive',
                ),
                _buildDivider(),
                _buildBasicRow(
                  Icons.translate_rounded,
                  'Mother tongue',
                  '${basics['tongue']}',
                  'Marathi',
                ),
                _buildDivider(),
                _buildBasicRow(
                  Icons.chat_bubble_outline_rounded,
                  'Communication style',
                  '${basics['commStyle']}',
                  null,
                ),
                _buildDivider(),
                _buildBasicRow(
                  Icons.smoke_free_rounded,
                  'Smoking',
                  '${basics['smoking']}',
                  null,
                ),
                _buildDivider(),
                _buildBasicRow(
                  Icons.directions_run_rounded,
                  'Fitness',
                  '${basics['fitness']}',
                  'Yoga • Trekking',
                ),
                _buildDivider(),
                _buildBasicRow(
                  Icons.explore_outlined,
                  'Travel',
                  '${basics['travel']}',
                  null,
                ),
                _buildDivider(),
                _buildBasicRow(
                  Icons.pets_rounded,
                  'Pets',
                  '${basics['pets']}',
                  null,
                ),
                _buildDivider(),
                _buildBasicRow(
                  Icons.nights_stay_outlined,
                  'Sleep',
                  '${basics['sleep']}',
                  null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: MiniRoseButton(
              onTap: () =>
                  _showComplimentSheet(context, user, target: 'Basics'),
            ),
          ),
          const SizedBox(height: 24),

          // Dating Goal Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DATING GOAL',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Colors.white.withValues(alpha: 0.8),
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Long-term, marriage-open',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'No pressure, no timelines — just looking for the right person to build something real with.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.9),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
                Positioned(
                  bottom: -34,
                  right: -10,
                  child: MiniRoseButton(
                    onTap: () => _showComplimentSheet(
                      context,
                      user,
                      target: 'Dating Goal',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // 4. Secondary Image 1 (Video Intro mockup or Photo)
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: CachedNetworkImage(
                  imageUrl: secImages[0],
                  height: 320,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    color: Colors.black.withValues(alpha: 0.1),
                  ),
                ),
              ),
              Positioned(
                bottom: 16,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Video intro • 0:28',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 12,
                right: 12,
                child: MiniRoseButton(
                  onTap: () => _showComplimentSheet(
                    context,
                    user,
                    target: 'Video Intro',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // 5. Prompt Card 1
          _buildPromptCard(
            context,
            user,
            '${prompts['prompt1']}',
            '${prompts['answer1']}',
          ),
          const SizedBox(height: 28),

          // 6. CAREER & AMBITION
          const Text(
            'CAREER & AMBITION',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              children: [
                _buildBasicRow(
                  Icons.school_outlined,
                  'Education',
                  '${basics['school']}',
                  'B. Des Fashion Design • 3rd year',
                ),
                _buildDivider(),
                _buildBasicRow(
                  Icons.work_outline_rounded,
                  'Work as',
                  user.profession,
                  'Freelance • 2 yrs exp',
                ),
                _buildDivider(),
                _buildBasicRow(
                  Icons.art_track_rounded,
                  'Work style',
                  'Creative • Hybrid',
                  null,
                ),
                _buildDivider(),
                _buildBasicRow(
                  Icons.trending_up_rounded,
                  'Ambition level',
                  '${basics['ambition']}',
                  null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: MiniRoseButton(
              onTap: () => _showComplimentSheet(
                context,
                user,
                target: 'Career & Ambition',
              ),
            ),
          ),
          const SizedBox(height: 24),

          // 7. Prompt Card 2
          _buildPromptCard(
            context,
            user,
            '${prompts['prompt2']}',
            '${prompts['answer2']}',
          ),
          const SizedBox(height: 28),

          // 8. Secondary Image 2
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: CachedNetworkImage(
                  imageUrl: secImages[1],
                  height: 320,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                bottom: 12,
                right: 12,
                child: MiniRoseButton(
                  onTap: () =>
                      _showComplimentSheet(context, user, target: 'Photo'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // 9. INTERESTS & HOBBIES
          const Text(
            'INTERESTS & HOBBIES',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: user.interests.map((interest) {
              return _buildInterestChip(interest);
            }).toList(),
          ),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerRight,
            child: MiniRoseButton(
              onTap: () =>
                  _showComplimentSheet(context, user, target: 'Interests'),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildDetailBadge(String type, String value, Color dotColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicRow(
    IconData icon,
    String label,
    String value,
    String? subtitle,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: Colors.grey.withValues(alpha: 0.15),
      indent: 54,
    );
  }

  Widget _buildPromptCard(
    BuildContext context,
    UserModel user,
    String prompt,
    String answer,
  ) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 15,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                prompt,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                answer,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                  height: 1.4,
                ),
              ),
            ],
          ),
          Positioned(
            bottom: -34,
            right: -10,
            child: MiniRoseButton(
              onTap: () => _showComplimentSheet(context, user),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInterestChip(String interest) {
    IconData getIcon(String category) {
      switch (category.toLowerCase()) {
        case 'music':
          return Icons.music_note_rounded;
        case 'photography':
          return Icons.camera_alt_rounded;
        case 'travel':
          return Icons.flight_takeoff_rounded;
        case 'art':
          return Icons.palette_rounded;
        case 'fitness':
          return Icons.directions_run_rounded;
        case 'cooking':
          return Icons.restaurant_rounded;
        case 'hiking':
          return Icons.landscape_rounded;
        case 'movies':
          return Icons.movie_rounded;
        case 'dancing':
          return Icons.nightlife_rounded;
        case 'reading':
          return Icons.menu_book_rounded;
        case 'gaming':
          return Icons.sports_esports_rounded;
        case 'coffee':
          return Icons.local_cafe_rounded;
        case 'nature':
          return Icons.eco_rounded;
        case 'pets':
          return Icons.pets_rounded;
        case 'yoga':
          return Icons.self_improvement_rounded;
        default:
          return Icons.star_rounded;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(getIcon(interest), size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(
            interest,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }

  UserModel _getShraddhaUserModel() {
    return UserModel(
      id: 'shraddha-21',
      title: 'Ms',
      firstName: 'Shraddha',
      lastName: '',
      gender: 'female',
      email: 'shraddha@example.com',
      age: 21,
      birthDate: '2005-06-27',
      phone: '+91 98765 43210',
      city: 'Pune',
      state: 'Maharashtra',
      country: 'India',
      pictureLarge:
          'https://images.unsplash.com/photo-1529626455594-4ff0802cfb7e?q=80&w=600&auto=format&fit=crop',
      pictureMedium:
          'https://images.unsplash.com/photo-1529626455594-4ff0802cfb7e?q=80&w=200&auto=format&fit=crop',
      pictureThumbnail:
          'https://images.unsplash.com/photo-1529626455594-4ff0802cfb7e?q=80&w=100&auto=format&fit=crop',
      matchPercentage: 74,
      trustPercentage: 98,
      replyTime: '~5m Reply',
      distance: '7 km away',
      profession: 'Fashion Designer',
      height: '5\'4"',
      relationshipGoal: 'Serious relationship',
      religion: 'Hinduism',
      languages: ['Marathi', 'Hindi', 'English'],
      interests: ['Fashion', 'Photography', 'Art', 'Travel'],
      lifestyle: {
        'smoking': 'Non-smoker',
        'fitness': 'Gym 4x/week',
        'travel': '4-5 trips/year',
        'pets': 'Cat parent',
        'sleep': 'Night Owl',
      },
      bio:
          'Fashion Designer & Creative Director. I believe in clean lines, bold colors, and being kind. Let’s create something beautiful together! 🎨✨',
      isVerified: true,
      isOnline: true,
    );
  }
}

class MiniRoseButton extends StatelessWidget {
  final VoidCallback onTap;

  const MiniRoseButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.25),
              blurRadius: 10,
              spreadRadius: 1,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Center(child: Text('🌹', style: TextStyle(fontSize: 18))),
      ),
    );
  }
}
