final RegExp _ascii = RegExp(r'^[\x00-\x7F]+$');

/// Trimmed compare. ASCII answers ignore case. Chinese answers stay literal.
bool answersMatch(String expected, String input) {
  final expectedTrimmed = expected.trim();
  final inputTrimmed = input.trim();
  if (expectedTrimmed.isEmpty || inputTrimmed.isEmpty) {
    return false;
  }
  if (_ascii.hasMatch(expectedTrimmed) && _ascii.hasMatch(inputTrimmed)) {
    return expectedTrimmed.toLowerCase() == inputTrimmed.toLowerCase();
  }
  return expectedTrimmed == inputTrimmed;
}
