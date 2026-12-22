import '../models/community_request.dart';
import '../models/skill_record.dart';

/// Sample neighbourhood data loaded on first launch (no online backend needed).
class SeedData {
  static List<SkillRecord> initialSkills() {
    final now = DateTime.now();
    return [
      SkillRecord(
        id: 'sk-1',
        memberName: 'Ananya Rao',
        skillName: 'Fan & Small Appliance Repair',
        category: 'Home Repair',
        description:
            'Fixes table fans, irons, mixers, and wall switches safely. Can advise on spare parts before purchase.',
        neighbourhood: 'Maple Court',
        availability: 'Weekdays, 6:30 PM – 8:30 PM',
        contactInfo: 'Apt 204 · +91 98401 11220',
        createdAt: now.subtract(const Duration(days: 12)),
      ),
      SkillRecord(
        id: 'sk-2',
        memberName: 'Karthik Menon',
        skillName: 'Plumbing & Leak Repair',
        category: 'Home Repair',
        description:
            'Helps repair dripping taps, kitchen sink leaks, flush tanks, and basic bathroom pipe fittings.',
        neighbourhood: 'Cedar Lane',
        availability: 'Sat–Sun, 9:00 AM – 1:00 PM',
        contactInfo: 'House 12 · +91 98402 33445',
        createdAt: now.subtract(const Duration(days: 10)),
      ),
      SkillRecord(
        id: 'sk-3',
        memberName: 'Meera Nair',
        skillName: 'Math & Science Tutoring',
        category: 'Tutoring',
        description:
            'Patient tutoring for school students (grades 6–12) in algebra, geometry, and physics exam prep.',
        neighbourhood: 'Banyan Park',
        availability: 'Mon–Fri, 5:00 PM – 7:30 PM',
        contactInfo: 'Apt 108 · +91 98403 55661',
        createdAt: now.subtract(const Duration(days: 9)),
      ),
      SkillRecord(
        id: 'sk-4',
        memberName: 'Rohan Verma',
        skillName: 'Wi-Fi, Phone & Laptop Setup',
        category: 'Tech Support',
        description:
            'Sets up home routers, backs up family photos, cleans slow laptops, and guides seniors on smartphones.',
        neighbourhood: 'Maple Court',
        availability: 'Evenings after 7 PM & Sundays',
        contactInfo: 'Apt 310 · +91 98404 77882',
        createdAt: now.subtract(const Duration(days: 7)),
      ),
      SkillRecord(
        id: 'sk-5',
        memberName: 'Priya Sundaram',
        skillName: 'Balcony Garden & Composting',
        category: 'Gardening',
        description:
            'Helps neighbours start herb pots, organic kitchen compost bins, and simple drip watering setups.',
        neighbourhood: 'Lakeview Block',
        availability: 'Saturday mornings, 7:30 AM – 10:30 AM',
        contactInfo: 'House 07 · +91 98405 99003',
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      SkillRecord(
        id: 'sk-6',
        memberName: 'David Thomas',
        skillName: 'First Aid & Blood Pressure Checks',
        category: 'Health & Care',
        description:
            'Retired nurse offering routine blood pressure monitoring, wound-care advice, and CPR guidance.',
        neighbourhood: 'Cedar Lane',
        availability: 'Daily on call, 8:00 AM – 8:00 PM',
        contactInfo: 'Apt 402 · +91 98406 12340',
        createdAt: now.subtract(const Duration(days: 4)),
      ),
      SkillRecord(
        id: 'sk-7',
        memberName: 'Lakshmi Iyer',
        skillName: 'Home Baking & Meal Prep',
        category: 'Cooking',
        description:
            'Shares weekend baking sessions and helps prepare simple meals for families recovering from illness.',
        neighbourhood: 'Banyan Park',
        availability: 'Sundays, 3:00 PM – 6:00 PM',
        contactInfo: 'House 19 · +91 98407 45671',
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      SkillRecord(
        id: 'sk-8',
        memberName: 'Rohan Verma',
        skillName: 'Resume & Interview Coaching',
        category: 'Tutoring',
        description:
            'Reviews college resumes and runs friendly mock interviews for graduates and job seekers.',
        neighbourhood: 'Maple Court',
        availability: 'Saturdays, 2:00 PM – 5:00 PM',
        contactInfo: 'Apt 310 · +91 98404 77882',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    ];
  }

  static List<CommunityRequest> initialRequests() {
    final now = DateTime.now();
    return [
      CommunityRequest(
        id: 'rq-1',
        title: 'Fix leaking kitchen sink',
        category: 'Home Repair',
        requestedBy: 'Kavya Subramanian',
        neighbourhood: 'Maple Court',
        description: 'Under-sink pipe drips steadily while washing dishes. Needs wrench inspection.',
        status: RequestStatus.inProgress,
        notes: 'Karthik planned a visit this Saturday morning.',
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      CommunityRequest(
        id: 'rq-2',
        title: 'Wi-Fi router setup for senior couple',
        category: 'Tech Support',
        requestedBy: 'Suresh Babu',
        neighbourhood: 'Cedar Lane',
        description: 'Need help configuring a new router password and reconnecting the smart TV.',
        status: RequestStatus.open,
        notes: 'Looking for someone free on a weekday evening.',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      CommunityRequest(
        id: 'rq-3',
        title: 'Algebra revision before school exam',
        category: 'Tutoring',
        requestedBy: 'Divya Ramesh',
        neighbourhood: 'Banyan Park',
        description: 'Looking for two short revision sessions covering linear equations for grade 9.',
        status: RequestStatus.inProgress,
        notes: 'Meera shared practice worksheets.',
        createdAt: now.subtract(const Duration(days: 4)),
      ),
      CommunityRequest(
        id: 'rq-4',
        title: 'Set up shared compost drum near park',
        category: 'Gardening',
        requestedBy: 'Residents Committee',
        neighbourhood: 'Lakeview Block',
        description: 'Needed guidance placing two aerobic compost drums and explaining sorting steps.',
        status: RequestStatus.completed,
        notes: 'Workshop completed with 11 families participating.',
        createdAt: now.subtract(const Duration(days: 10)),
      ),
    ];
  }
}
