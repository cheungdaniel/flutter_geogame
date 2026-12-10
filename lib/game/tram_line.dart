/// Ten Hong Kong Island tram stops, west to east in game order.
///
/// Coordinates are the tram-side point (WGS84), not the hillside street.
/// 西港城 is geographically a little west of 港澳碼頭; dice steps follow
/// this numbered order, not the map distance.
class TramStop {
  const TramStop({
    required this.order,
    required this.name,
    required this.code,
    required this.area,
    required this.latitude,
    required this.longitude,
    required this.secretCandidate,
    required this.blurb,
    required this.photoTask,
    required this.researchQuestion,
    required this.researchHint,
    required this.researchKeys,
  });

  final int order;
  final String name;
  final String code;
  final String area;
  final double latitude;
  final double longitude;
  final bool secretCandidate;
  final String blurb;
  final String photoTask;
  final String researchQuestion;
  final String researchHint;
  final List<String> researchKeys;

  String get listTitle => '$order $name';
}

const List<TramStop> kTramStops = <TramStop>[
  TramStop(
    order: 1,
    name: '港澳碼頭',
    code: '19E',
    area: '上環',
    latitude: 22.28815,
    longitude: 114.15185,
    secretCandidate: true,
    blurb: '上環西面電車站，近港澳碼頭同信德中心。以前上環海旁日間係巴士總站，夜晚有粵劇、占卜同小販。',
    photoTask: '影碼頭／信德中心一帶電車站同路牌',
    researchQuestion: '呢一帶以前日間同夜晚分別有咩活動？',
    researchHint: '日間巴士總站；夜晚粵劇、占卜、小販',
    researchKeys: <String>['巴士', '粵劇'],
  ),
  TramStop(
    order: 2,
    name: '上環（西港城）總站',
    code: '總站',
    area: '上環',
    latitude: 22.28722,
    longitude: 114.15048,
    secretCandidate: true,
    blurb: '德輔道中 323 號西港城旁。前身舊上環街市北座，1906 落成，1990 列法定古蹟。',
    photoTask: '影西港城紅磚外牆同電車總站',
    researchQuestion: '西港城前身係咩？邊年落成？邊年列古蹟？',
    researchHint: '舊上環街市北座；1906；1990',
    researchKeys: <String>['街市', '1906', '1990'],
  ),
  TramStop(
    order: 3,
    name: '禧利街',
    code: '21E',
    area: '上環',
    latitude: 22.28655,
    longitude: 114.15145,
    secretCandidate: true,
    blurb: '近港鐵上環站。街名紀念首席裁判司奚禮爾。沿街有舊樓、地鋪同地鐵出口。',
    photoTask: '影禧利街路牌同地鐵出口一帶',
    researchQuestion: '禧利街嘅街名紀念邊位？',
    researchHint: '首席裁判司奚禮爾',
    researchKeys: <String>['奚禮爾'],
  ),
  TramStop(
    order: 4,
    name: '機利文街',
    code: '23E',
    area: '上環',
    latitude: 22.28605,
    longitude: 114.15255,
    secretCandidate: false,
    blurb: '上環同中環之間，沿德輔道中。再向東就近中環街市同恆生銀行總行。',
    photoTask: '影機利文街路牌同德輔道中電車軌',
    researchQuestion: '機利文街位處邊兩個區之間？',
    researchHint: '上環／中環之間',
    researchKeys: <String>['上環', '中環'],
  ),
  TramStop(
    order: 5,
    name: '租庇利街',
    code: '25E',
    area: '中環',
    latitude: 22.28485,
    longitude: 114.15535,
    secretCandidate: true,
    blurb: '近中環街市（皇后大道中 93／德輔道中 80）。1939 包浩斯，2021 活化重開。',
    photoTask: '影外牆「中環街市」字樣',
    researchQuestion: '中環街市以前做咩？邊年活化重開？',
    researchHint: '街市；2021',
    researchKeys: <String>['街市', '2021'],
  ),
  TramStop(
    order: 6,
    name: '砵甸乍街',
    code: '72W',
    area: '中環',
    latitude: 22.28415,
    longitude: 114.15585,
    secretCandidate: true,
    blurb: '俗稱石板街，約 1850 花崗岩石板，一級歷史建築。上荷李活道即大館。',
    photoTask: '影石板石級同路牌',
    researchQuestion: '點解街坊叫佢石板街？大約邊年鋪石？',
    researchHint: '花崗岩石板；約 1850',
    researchKeys: <String>['石板', '1850'],
  ),
  TramStop(
    order: 7,
    name: '畢打街',
    code: '27E',
    area: '中環',
    latitude: 22.28255,
    longitude: 114.15785,
    secretCandidate: false,
    blurb: '近港鐵中環站同置地廣場。中環核心商業區電車站。',
    photoTask: '影畢打街路牌同中環站／置地廣場一帶',
    researchQuestion: '畢打街電車站附近有邊兩個主要地標？',
    researchHint: '港鐵中環站、置地廣場',
    researchKeys: <String>['中環', '置地'],
  ),
  TramStop(
    order: 8,
    name: '雪廠街',
    code: '29E',
    area: '中環',
    latitude: 22.28195,
    longitude: 114.15855,
    secretCandidate: true,
    blurb: '連接都爹利街石階，上下共四盞煤氣路燈，1979 列法定古蹟。',
    photoTask: '影都爹利街石階同煤氣路燈',
    researchQuestion: '都爹利街石階有幾盞煤氣路燈？邊年列古蹟？',
    researchHint: '四盞；1979',
    researchKeys: <String>['四', '1979'],
  ),
  TramStop(
    order: 9,
    name: '銀行街',
    code: '31E',
    area: '中環',
    latitude: 22.28085,
    longitude: 114.15955,
    secretCandidate: false,
    blurb: '附近有滙豐總行同中銀大廈。香港首座大會堂舊址就喺呢一帶，1869 開幕。',
    photoTask: '影滙豐／中銀一帶同紀念牌匾',
    researchQuestion: '銀行街附近有邊兩座銀行大廈？首座大會堂邊年開幕？',
    researchHint: '滙豐總行、中銀大廈；1869',
    researchKeys: <String>['滙豐', '1869'],
  ),
  TramStop(
    order: 10,
    name: '美利道',
    code: '33E',
    area: '中環',
    latitude: 22.27955,
    longitude: 114.16185,
    secretCandidate: true,
    blurb: '中環東面，近金鐘。遮打花園以前係香港木球會。美利樓後來搬去赤柱重建。',
    photoTask: '影美利道／遮打花園一帶',
    researchQuestion: '遮打花園以前係咩？美利樓而家搬咗去邊？',
    researchHint: '香港木球會；赤柱',
    researchKeys: <String>['木球', '赤柱'],
  ),
];

TramStop stopByOrder(int order) => kTramStops[order - 1];

int stepsBetween(int fromOrder, int toOrder) => toOrder - fromOrder;

class DiceLanding {
  const DiceLanding({
    required this.steps,
    required this.landOrder,
    required this.choiceOrders,
  });

  final int steps;
  final int landOrder;
  final List<int> choiceOrders;
}

/// Walk [steps] stops east from [fromOrder]. Choices are the stop the
/// piece lands on, and the next one if it exists.
DiceLanding landFromDice(int fromOrder, int steps) {
  final clampedSteps = steps < 1 ? 1 : steps;
  var land = fromOrder + clampedSteps;
  if (land > kTramStops.length) {
    land = kTramStops.length;
  }
  final choices = <int>[land];
  if (land + 1 <= kTramStops.length) {
    choices.add(land + 1);
  }
  return DiceLanding(
      steps: clampedSteps, landOrder: land, choiceOrders: choices);
}

/// Two further stops for the tram option, past the dice landing.
List<int> tramChoices(int fromOrder) {
  final orders = <int>[];
  for (final extra in <int>[3, 5]) {
    final order = fromOrder + extra;
    if (order <= kTramStops.length && !orders.contains(order)) {
      orders.add(order);
    }
  }
  if (orders.isEmpty) {
    for (var order = fromOrder + 1; order <= kTramStops.length; order++) {
      orders.add(order);
    }
  }
  return orders;
}

bool researchMatches(TramStop stop, String answer) {
  final compact = answer.replaceAll(RegExp(r'\s+'), '');
  if (compact.isEmpty) {
    return false;
  }
  return stop.researchKeys.every(compact.contains);
}

enum MissionKind { photo, research, prNotes, prFilm }

int missionCredit(MissionKind kind, {required bool raised}) {
  switch (kind) {
    case MissionKind.photo:
      return raised ? 10 : 5;
    case MissionKind.research:
      return raised ? 15 : 10;
    case MissionKind.prNotes:
      return raised ? 10 : 5;
    case MissionKind.prFilm:
      return raised ? 20 : 15;
  }
}

class StopScore {
  const StopScore({
    required this.photo,
    required this.research,
    required this.prNotes,
    required this.prFilm,
    required this.raised,
    required this.cancelled,
  });

  final bool photo;
  final bool research;
  final bool prNotes;
  final bool prFilm;
  final bool raised;
  final bool cancelled;

  int get points {
    if (cancelled) {
      return 0;
    }
    var total = 0;
    if (photo) {
      total += missionCredit(MissionKind.photo, raised: raised);
    }
    if (research) {
      total += missionCredit(MissionKind.research, raised: raised);
    }
    if (prFilm) {
      total += missionCredit(MissionKind.prFilm, raised: raised);
    } else if (prNotes) {
      total += missionCredit(MissionKind.prNotes, raised: raised);
    }
    return total;
  }

  bool get hasAnyMission => photo || research || prNotes || prFilm;
}

/// 示例分數。唔係其他電話傳過嚟。
const Map<int, int> kExampleTeamScores = <int, int>{
  1: 55,
  2: 30,
  3: 60,
  4: 25,
  5: 40,
  6: 40,
};

class BoardRow {
  const BoardRow(
      {required this.team, required this.score, required this.example});

  final int team;
  final int score;
  final bool example;
}

List<BoardRow> buildBoard(int ourTeam, int ourScore) {
  final rows = <BoardRow>[];
  for (var team = 1; team <= 6; team++) {
    if (team == ourTeam) {
      rows.add(BoardRow(team: team, score: ourScore, example: false));
    } else {
      rows.add(BoardRow(
        team: team,
        score: kExampleTeamScores[team] ?? 0,
        example: true,
      ));
    }
  }
  rows.sort((a, b) {
    final byScore = b.score.compareTo(a.score);
    if (byScore != 0) {
      return byScore;
    }
    return a.team.compareTo(b.team);
  });
  return rows;
}

bool leaderboardOpen(DateTime now, {required bool preview}) {
  if (preview) {
    return true;
  }
  return now.hour > 12 || (now.hour == 12 && now.minute >= 45);
}

int presentationCredit({required int themes, required bool usedInterviews}) {
  if (themes >= 3 && usedInterviews) {
    return 15;
  }
  if (themes >= 2) {
    return 10;
  }
  if (themes >= 1) {
    return 5;
  }
  return 0;
}
