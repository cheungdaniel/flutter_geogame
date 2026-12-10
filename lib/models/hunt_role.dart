/// Duties on one team. The handwritten sheet numbered these
/// inconsistently, so the order of this enum is not a ranking.
enum HuntRole {
  leader,
  research,
  finance,
  photographer,
  pr,
}

HuntRole? huntRoleFromId(String? id) {
  if (id == null || id.isEmpty) {
    return null;
  }
  for (final role in HuntRole.values) {
    if (role.name == id) {
      return role;
    }
  }
  return null;
}
