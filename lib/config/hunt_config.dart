/// Knobs for the Hong Kong Island City Hunt.
///
/// Change [kTeamCount] when the organiser settles the headcount.
/// The yearly plan mentions about 70 participants. The handwritten
/// rundown says 6 teams / 30 people, so the default is 6.
const int kTeamCount = 6;

/// Samples that must fall inside the unlock radius before the
/// answer button enables. One GPS jump should not open the stage.
const int kUnlockStableSamples = 3;

/// If reported accuracy is worse than this (and worse than the
/// stage radius), the answer button stays disabled.
const double kMinUsableAccuracyMeters = 35;

/// How often the web and mobile clients ask for a fresh fix.
const Duration kLocationPollInterval = Duration(seconds: 2);
