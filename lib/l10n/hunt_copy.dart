import 'package:flutter_geogame/models/hunt_role.dart';

/// All player-facing copy, Traditional Chinese (Hong Kong).
class HuntCopy {
  static const String appTitle = '港島城市定向';
  static const String appTitleEn = 'City Hunt';
  static const String organiserName = '基督教勵行會安泰服務中心';
  static const String organiserNameEn =
      'Christian Action On Tai Service Centre';
  static const String chipLeadership = '領袖訓練';
  static const String chipCommunication = '溝通';
  static const String chipCareer = '職業探索';
  static const String routeLine = '中環街市 → 石板街 → 大館 → 灣仔藍屋 → 維園女皇銅像';
  static const String routeMeta = '五站步行 · 行到現場先答到 · 每隊有自己嘅崗位';
  static const String start = '開始';
  static const String continueHunt = '繼續尋寶';
  static const String viewResults = '睇成績';
  static const String restart = '重新開始';
  static const String previewLabel = '主辦預覽';
  static const String previewHelp = '開啟之後，唔使行到現場都可以試晒成個流程。正式活動請保持關閉。';
  static const String layoutPreview = '版面預覽';
  static const String loading = '路線載入緊…';
  static const String loadFailed = '路線載入唔到，請重新開啟頁面。';

  static const String registerTitle = '註冊';
  static const String nameLabel = '姓名';
  static const String schoolLabel = '學校';
  static const String nameHint = '你嘅名';
  static const String schoolHint = '就讀學校';
  static const String next = '下一步';
  static const String nameRequired = '請填寫姓名';
  static const String schoolRequired = '請填寫學校';

  static const String teamTitle = '加入隊伍';
  static const String draw = '抽籤';
  static const String drawing = '抽緊…';
  static const String confirmTeam = '確認隊伍';
  static const String yourTeam = '你嘅隊伍';
  static const String drawResult = '抽籤結果';

  static String teamIntro(int count) => '今次有 $count 隊。可以自己揀主辦分配嘅隊伍，或者抽籤隨機加入。';

  static const String captainTitle = '選隊長';
  static const String captainQuestion = '你係咪呢一隊嘅隊長？';
  static const String captainHelp = '隊長負責集合、睇時間，同確認每位隊員做完自己崗位。';
  static const String iAmCaptain = '我是隊長';
  static const String iAmNotCaptain = '我不是隊長';
  static const String startHunt = '開始尋寶';

  static const String rolesTitle = '揀崗位';
  static const String rolesHelp = '手寫分工嘅編號唔一致，所以呢度唔當次序。抽籤會喺其餘崗位入面隨機派一個。';
  static const String drawRole = '抽籤分配崗位';
  static const String yourRole = '你嘅崗位';
  static const String confirmRole = '用呢個崗位開始';

  static const String roleLeader = '隊長';
  static const String roleResearch = '資料搜集';
  static const String roleFinance = '財務';
  static const String rolePhotographer = '攝影師';
  static const String rolePr = '宣傳 PR';

  static const String dutyLeader = '帶住隊伍：集合、讀出線索、睇時間。確認每個人都做完自己崗位，先至去下一站。';
  static const String dutyResearch = '喺現場搵資料，核對線索，幫隊伍寫低答案要嘅重點。';
  static const String dutyFinance = '睇呢一站使唔使錢，記錄隊伍嘅開支。公眾地方如果免費，都要記低。';
  static const String dutyPhotographer = '每一站影低地標同隊伍。可以即場影相、拍片，亦可以喺相簿揀。';
  static const String dutyPr = '訪問路人關於職業同職業訓練，用文字記低。回到起點之後，由你整理成一段匯報。';

  static const String checkGathered = '已集合隊伍';
  static const String checkReadClue = '已讀出線索';
  static const String checkRolesDone = '每位隊員都做完崗位';

  static const String taskHeading = '呢一站要做';
  static const String researchNoteLabel = '我搵到嘅資料';
  static const String researchHint = '寫低你喺現場見到嘅資料';
  static const String financeNoteLabel = '開支紀錄';
  static const String financeHint = '入場費、茶水或者其他開支。免費就寫「免費」。';
  static const String interviewLabel = '訪問紀錄';
  static const String interviewHint = '路人點答關於職業同職業訓練';
  static const String takePhoto = '影相';
  static const String pickPhoto = '從相簿揀相';
  static const String takeVideo = '拍片';
  static const String pickVideo = '從相簿揀片';
  static const String mediaFailed = '呢部裝置而家攞唔到相片或影片。';
  static const String mediaEmpty = '呢一站未有相片或影片。';
  static const String remove = '移除';
  static const String savedWithoutPreview = '已記錄（重新載入後縮圖唔會留低）';
  static const String otherRoles = '睇晒所有崗位';

  static const String timeLabel = '時間';
  static const String scoreLabel = '分數';
  static const String stageLabel = '關卡';
  static const String answerButton = '回答問題';
  static const String clueButton = '提示線索';
  static const String clueTitle = '現場線索';
  static const String close = '關閉';
  static const String answerTitle = '回答問題';
  static const String answerHint = '請輸入呢一站嘅答案';
  static const String cancel = '取消';
  static const String confirm = '確認';
  static const String answerEmpty = '請先寫低答案';
  static const String answerWrong = '答案唔正確，再睇清楚現場線索啦。';
  static const String answerCorrect = '答啱咗！下一站已經解鎖。';
  static const String answerFinished = '答啱咗！你已經完成全部關卡。';
  static const String previewBanner = '預覽模式：可以唔使行到現場就回答問題。';
  static const String arrived = '已到達目標，可以回答';
  static const String warming = '位置穩定緊，請企定少少';
  static const String locDenied = '尚未授權定位，無法確認你係咪已經到達。';
  static const String locService = '請先開啟裝置嘅定位服務。';
  static const String locFixing = '正在定位…';
  static const String openLocationSettings = '開啟定位權限';
  static const String webLocationHelp = '請喺瀏覽器允許呢個網頁使用位置。';

  static String distanceRemaining(int meters) => '距離目標還有 $meters 米';

  static String locInaccurate(int meters) =>
      '定位準確度不足（約 $meters 米誤差），請行去空曠少少嘅位置再試。';

  static String stageProgress(int current, int total) => '$current/$total';

  static String points(int value) => '$value 分';

  static const String resultsTitle = '回到起點';
  static const String resultsHeadline = '恭喜！全部關卡完成';
  static const String totalTime = '總耗時';
  static const String totalScore = '總得分';
  static const String stageScores = '各站分數';
  static const String roleWork = '崗位紀錄';
  static const String noNotes = '未有紀錄';
  static const String playAgain = '再玩一次';
  static const String prPresent = '宣傳崗位負責整理最後匯報。下面係你沿途記低嘅訪問。';

  static String photoCount(int count) => '相片 $count';

  static String videoCount(int count) => '影片 $count';

  static String roleName(HuntRole role) {
    switch (role) {
      case HuntRole.leader:
        return roleLeader;
      case HuntRole.research:
        return roleResearch;
      case HuntRole.finance:
        return roleFinance;
      case HuntRole.photographer:
        return rolePhotographer;
      case HuntRole.pr:
        return rolePr;
    }
  }

  static String roleDuty(HuntRole role) {
    switch (role) {
      case HuntRole.leader:
        return dutyLeader;
      case HuntRole.research:
        return dutyResearch;
      case HuntRole.finance:
        return dutyFinance;
      case HuntRole.photographer:
        return dutyPhotographer;
      case HuntRole.pr:
        return dutyPr;
    }
  }

  static String stageTask(HuntRole role, String stageId) {
    final table = switch (role) {
      HuntRole.leader => _leaderTasks,
      HuntRole.research => _researchTasks,
      HuntRole.finance => _financeTasks,
      HuntRole.photographer => _photoTasks,
      HuntRole.pr => _prTasks,
    };
    return table[stageId] ?? roleDuty(role);
  }

  static const Map<String, String> _leaderTasks = <String, String>{
    'hk01': '到達街市之後先集合，讀出線索，等各崗位做完先答題。',
    'hk02': '石級比較窄，排好隊伍再上路。讀線索，確認崗位做完。',
    'hk03': '喺荷李活道閘口集合，唔使入展覽都答到。確認大家做完崗位。',
    'hk04': '灣仔呢一站距離遠啲，出發前講定集合時間。',
    'hk05': '最後一站。答完之後帶隊伍回到起點，準備聽宣傳崗位匯報。',
  };

  static const Map<String, String> _researchTasks = <String, String>{
    'hk01': '企喺皇后大道中，搵大樓外牆嘅中文全名，同埋呢座樓以前係做咩。',
    'hk02': '睇路牌同地面。官名同街坊叫法唔同，寫低你見到嘅名。',
    'hk03': '喺荷李活道閘口睇清楚中文名稱，得兩個字。',
    'hk04': '數有走廊露台嘅主樓有幾多層（唔計天台），再睇外牆顏色。',
    'hk05': '睇銅像同說明，搵呢位人物嘅中文稱呼，四個字。',
  };

  static const Map<String, String> _financeTasks = <String, String>{
    'hk01': '中環街市公眾入口使唔使買票？有開支就記低金額。',
    'hk02': '石板街係公眾街道。如果有人買水或者小食，記低金額。',
    'hk03': '大館公眾入場使唔使錢？個別展覽如果另計，記低你見到嘅收費。',
    'hk04': '藍屋喺街外參觀使唔使錢？記低。',
    'hk05': '維園入場使唔使錢？順便匯總成日開支。',
  };

  static const Map<String, String> _photoTasks = <String, String>{
    'hk01': '影低街市外牆上面嘅中文名，同埋你哋成隊人。',
    'hk02': '影低腳下嘅石級同附近路牌。',
    'hk03': '影低荷李活道閘口同場地個名。',
    'hk04': '影低藍色外牆，影到可以數層數。',
    'hk05': '影低銅像同說明牌，再影一張成隊人。',
  };

  static const Map<String, String> _prTasks = <String, String>{
    'hk01': '問路人：街市活化之後，呢度有咩工作機會？',
    'hk02': '問路人而家做緊咩工作，同埋行呢段路嘅感覺。',
    'hk03': '問路人對古蹟、導賞或者文化工作有咩睇法。',
    'hk04': '問路人舊區活化同社區工作，年青人可以點參與。',
    'hk05': '問路人嘅職業，同埋會點樣鼓勵青年參加職業訓練。整理成一段匯報。',
  };
}
