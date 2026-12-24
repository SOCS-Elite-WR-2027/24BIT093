import '../data/seed_data.dart';
import '../models/community_request.dart';
import '../models/skill_record.dart';

export '../data/seed_data.dart';

/// Service wrapper exposing initial offline sample records for first launch/reset.
class SeedDataService {
  List<SkillRecord> getInitialSkills() => SeedData.initialSkills();

  List<CommunityRequest> getInitialRequests() => SeedData.initialRequests();
}
