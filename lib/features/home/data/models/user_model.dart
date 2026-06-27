import 'dart:math';

class UserModel {
  final String id;
  final String title;
  final String firstName;
  final String lastName;
  final String gender;
  final String email;
  final int age;
  final String birthDate;
  final String phone;
  final String city;
  final String state;
  final String country;
  final String pictureLarge;
  final String pictureMedium;
  final String pictureThumbnail;

  // Custom generated fields for Premium Dating App
  final int matchPercentage;
  final int trustPercentage;
  final String replyTime;
  final String distance;
  final String profession;
  final String height;
  final String relationshipGoal;
  final String religion;
  final List<String> languages;
  final List<String> interests;
  final Map<String, String>
  lifestyle; // {smoking: 'No', drinking: 'Socially', ...}
  final String bio;
  final bool isVerified;
  final bool isOnline;

  UserModel({
    required this.id,
    required this.title,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.email,
    required this.age,
    required this.birthDate,
    required this.phone,
    required this.city,
    required this.state,
    required this.country,
    required this.pictureLarge,
    required this.pictureMedium,
    required this.pictureThumbnail,
    required this.matchPercentage,
    required this.trustPercentage,
    required this.replyTime,
    required this.distance,
    required this.profession,
    required this.height,
    required this.relationshipGoal,
    required this.religion,
    required this.languages,
    required this.interests,
    required this.lifestyle,
    required this.bio,
    required this.isVerified,
    required this.isOnline,
  });

  String get fullName => '$firstName $lastName';
  String get locationString => '$city, $country';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final nameMap = json['name'] as Map<String, dynamic>? ?? {};
    final fName = nameMap['first'] as String? ?? 'User';
    final lName = nameMap['last'] as String? ?? '';
    final titleVal = nameMap['title'] as String? ?? '';

    final genderVal = json['gender'] as String? ?? 'female';

    final dobMap = json['dob'] as Map<String, dynamic>? ?? {};
    final ageVal = dobMap['age'] as int? ?? 25;
    final dobDate = dobMap['date'] as String? ?? '';

    final pictureMap = json['picture'] as Map<String, dynamic>? ?? {};
    final picLarge =
        pictureMap['large'] as String? ??
        'https://randomuser.me/api/portraits/women/1.jpg';
    final picMedium =
        pictureMap['medium'] as String? ??
        'https://randomuser.me/api/portraits/women/1.jpg';
    final picThumb =
        pictureMap['thumbnail'] as String? ??
        'https://randomuser.me/api/portraits/women/1.jpg';

    final locationMap = json['location'] as Map<String, dynamic>? ?? {};
    final cityVal = locationMap['city'] as String? ?? 'New York';
    final stateVal = locationMap['state'] as String? ?? 'NY';
    final countryVal = locationMap['country'] as String? ?? 'USA';

    final emailVal = json['email'] as String? ?? '';
    final phoneVal = json['phone'] as String? ?? '';
    final idMap = json['id'] as Map<String, dynamic>? ?? {};
    final idVal =
        idMap['value'] as String? ?? Random().nextInt(1000000).toString();

    // Generate random premium profile details
    final random = Random(fName.hashCode + lName.hashCode);
    final match = 70 + random.nextInt(29); // 70% to 98%
    final trust = 80 + random.nextInt(20); // 80% to 99%
    // final mins = 2 + random.nextInt(15);
    const reply = '~5m Reply';
    final distNum = (0.5 + random.nextDouble() * 15).toStringAsFixed(1);
    final dist = '$distNum km away';

    final professions = [
      'UI/UX Designer',
      'Fashion Photographer',
      'Interior Architect',
      'Software Engineer',
      'Digital Marketer',
      'Art Director',
      'Clinical Psychologist',
      'Journalist',
      'Culinary Chef',
      'Fitness Coach',
    ];
    final prof = professions[random.nextInt(professions.length)];
    final heightCm = 155 + random.nextInt(30);
    final hStr = '$heightCm cm';

    final goals = [
      'Long-term relationship',
      'Open to chat & see',
      'Looking for friends',
      'Casual relationship',
    ];
    final goal = goals[random.nextInt(goals.length)];

    final religions = [
      'Spiritual',
      'Christian',
      'Jewish',
      'Muslim',
      'Buddhist',
      'Hindu',
      'Agnostic',
      'Atheist',
    ];
    final rel = religions[random.nextInt(religions.length)];

    final langOptions = [
      'English',
      'Spanish',
      'French',
      'German',
      'Italian',
      'Japanese',
      'Mandarin',
    ];
    final langCount = 1 + random.nextInt(2);
    final langs = <String>[];
    while (langs.length < langCount) {
      final l = langOptions[random.nextInt(langOptions.length)];
      if (!langs.contains(l)) langs.add(l);
    }

    final bios = [
      'Passionate about design, coffee, and finding the perfect view. Let’s talk about art, travel, or anything under the sun! ✨',
      'Avid reader, plant lover, and full-time dreamer. Looking for someone to share morning runs and late-night talks with.',
      'Food enthusiast, vinyl collector, and code crafter. I believe in good vibes, deep conversations, and exploring new cities.',
      'Always up for a new adventure. Whether it’s hiking up a mountain or exploring a local museum, let’s make memories together!',
      'Lifelong learner, fitness junkie, and dog lover. Let’s grab a cup of coffee and see where the conversation leads.',
      'Artistic soul, tea connoisseur, and photography lover. Capturing the world one frame at a time. Looking for a partner in crime.',
      'Music lover, travel junkie, and self-proclaimed chef. Tell me your favorite song and let’s connect!',
    ];
    final bioVal = bios[random.nextInt(bios.length)];

    final interestOptions = [
      'Music',
      'Photography',
      'Travel',
      'Art',
      'Fitness',
      'Cooking',
      'Hiking',
      'Movies',
      'Dancing',
      'Reading',
      'Gaming',
      'Coffee',
      'Nature',
      'Pets',
      'Yoga',
    ];
    final interestCount = 4 + random.nextInt(3); // 4 to 6 interests
    final userInterests = <String>[];
    while (userInterests.length < interestCount) {
      final interest = interestOptions[random.nextInt(interestOptions.length)];
      if (!userInterests.contains(interest)) {
        userInterests.add(interest);
      }
    }

    final smokingOptions = ['No', 'Socially', 'Yes'];
    final drinkingOptions = ['No', 'Socially', 'Regularly'];
    final exerciseOptions = ['Daily', 'Weekly', 'Rarely', 'No'];
    final dietOptions = ['Healthy', 'Vegetarian', 'Vegan', 'Everything'];
    final petsOptions = ['Dogs', 'Cats', 'None', 'All pets'];

    final lifestyleMap = {
      'Smoking': smokingOptions[random.nextInt(smokingOptions.length)],
      'Drinking': drinkingOptions[random.nextInt(drinkingOptions.length)],
      'Exercise': exerciseOptions[random.nextInt(exerciseOptions.length)],
      'Diet': dietOptions[random.nextInt(dietOptions.length)],
      'Pets': petsOptions[random.nextInt(petsOptions.length)],
    };

    final verified = random.nextDouble() > 0.3; // 70% verified
    final online = random.nextDouble() > 0.5; // 50% online

    return UserModel(
      id: idVal,
      title: titleVal,
      firstName: fName,
      lastName: lName,
      gender: genderVal,
      email: emailVal,
      age: ageVal,
      birthDate: dobDate,
      phone: phoneVal,
      city: cityVal,
      state: stateVal,
      country: countryVal,
      pictureLarge: picLarge,
      pictureMedium: picMedium,
      pictureThumbnail: picThumb,
      matchPercentage: match,
      trustPercentage: trust,
      replyTime: reply,
      distance: dist,
      profession: prof,
      height: hStr,
      relationshipGoal: goal,
      religion: rel,
      languages: langs,
      interests: userInterests,
      lifestyle: lifestyleMap,
      bio: bioVal,
      isVerified: verified,
      isOnline: online,
    );
  }
}
