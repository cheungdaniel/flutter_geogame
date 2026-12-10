import 'package:material_ui/material_ui.dart';

// 視覺微調遊樂場。
// 改呢個檔案最上面嘅常數，儲存之後 Hot Reload。
// 位置同尺寸全部擺喺度，唔好寫死喺下面嘅 Widget 樹。
// 呢啲 const 會編入 build()，Hot Reload 通常即刻見到；如果個數冇變，用 Hot Restart。
// 呢頁唔連地圖、GPS、Firebase，撳掣只會 debugPrint。

// ---------------------------------------------------------------------------
// 成頁（預覽底同中間提示）
// ---------------------------------------------------------------------------
const Color kPlaygroundBackground = Color(0xFFF7E9F3);
const Alignment kPlaygroundHintAlignment = Alignment(0.0, -0.18);
const double kPlaygroundHintFontSize = 14.0;
const double kPlaygroundHintHorizontalPadding = 28.0;
const Color kPlaygroundHintColor = Color(0xFF2C3142);

// ---------------------------------------------------------------------------
// 頂部浮動狀態列
// ---------------------------------------------------------------------------
const Alignment kStatusBarAlignment = Alignment.topCenter;
const double kStatusBarTop = 12.0;
const double kStatusBarLeft = 12.0;
const double kStatusBarRight = 12.0;
const double kStatusBarHeight = 64.0;
const double kStatusBarRadius = 18.0;
const double kStatusBarElevation = 8.0;
const double kStatusBarInnerHorizontalPadding = 8.0;
const double kStatusBarLabelFontSize = 12.0;
const double kStatusBarValueFontSize = 20.0;
const double kStatusBarLabelGap = 2.0;
const Color kStatusBarBackground = Color(0xF7FFFFFF);
const Color kStatusBarLabelColor = Color(0xFF5F6B73);
const Color kStatusBarValueColor = Color(0xFF1C2830);

const String kPreviewTimeLabel = '時間';
const String kPreviewTimeValue = '05:20';
const String kPreviewScoreLabel = '分數';
const String kPreviewScoreValue = '100';
const String kPreviewStageLabel = '關卡';
const String kPreviewStageValue = '1/5';

// ---------------------------------------------------------------------------
// 底部「解鎖關卡」—— 兩個狀態一齊顯示，唔係切換
// ---------------------------------------------------------------------------
const Alignment kUnlockAlignment = Alignment.bottomCenter;
const double kUnlockLeft = 16.0;
const double kUnlockRight = 16.0;
const double kUnlockBottom = 120.0;
const double kUnlockIntroFontSize = 13.0;
const double kUnlockIntroBottomGap = 12.0;
const double kUnlockPairGap = 18.0;
const double kUnlockCaptionFontSize = 13.0;
const double kUnlockCaptionGap = 6.0;
const double kUnlockButtonWidth = 220.0;
const double kUnlockButtonHeight = 52.0;
const double kUnlockButtonRadius = 14.0;
const double kUnlockButtonFontSize = 18.0;
const Color kUnlockCaptionColor = Color(0xFF2C3142);

const double kUnlockDisabledElevation = 0.0;
const Color kUnlockDisabledBackground = Color(0xFFB0B6BA);
const Color kUnlockDisabledForeground = Color(0xFF5C656B);

const double kUnlockEnabledElevation = 6.0;
const Color kUnlockEnabledBackground = Color(0xFFE98BB4);
const Color kUnlockEnabledForeground = Color(0xFFFFFFFF);

const String kUnlockIntroText = '兩個狀態一齊擺出嚟對吓';
const String kUnlockButtonLabel = '解鎖關卡';
const String kUnlockDisabledCaption = '距離過遠';
const String kUnlockEnabledCaption = '35米內可點擊';

// ---------------------------------------------------------------------------
// 右下角圓形「提示線索」
// ---------------------------------------------------------------------------
const Alignment kClueFabAlignment = Alignment.bottomRight;
const double kClueFabRight = 16.0;
const double kClueFabBottom = 20.0;
const double kClueFabSize = 84.0;
const double kClueFabElevation = 8.0;
const double kClueFabFontSize = 13.0;
const double kClueFabInnerPadding = 10.0;
const Color kClueFabBackground = Color(0xFF7EB0E8);
const Color kClueFabForeground = Color(0xFFFFFFFF);
const String kClueFabLabel = '提示線索';

class UiPlaygroundScreen extends StatelessWidget {
  const UiPlaygroundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPlaygroundBackground,
      appBar: AppBar(
        title: Text('UI 預覽'),
      ),
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            _previewHint(),
            _statusBar(),
            _unlockButtons(),
            _clueFab(),
          ],
        ),
      ),
    );
  }
}

Widget _previewHint() {
  return Align(
    alignment: kPlaygroundHintAlignment,
    child: Padding(
      padding: EdgeInsets.symmetric(
        horizontal: kPlaygroundHintHorizontalPadding,
      ),
      child: Text(
        '呢版淨係睇版面。\n撳落去唔會真係解鎖，亦唔會連去地圖或者 Firebase。',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: kPlaygroundHintColor,
          fontSize: kPlaygroundHintFontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}

Widget _statusBar() {
  return Align(
    alignment: kStatusBarAlignment,
    child: Padding(
      padding: EdgeInsets.only(
        top: kStatusBarTop,
        left: kStatusBarLeft,
        right: kStatusBarRight,
      ),
      child: Material(
        color: kStatusBarBackground,
        elevation: kStatusBarElevation,
        borderRadius: BorderRadius.circular(kStatusBarRadius),
        child: Container(
          height: kStatusBarHeight,
          padding: EdgeInsets.symmetric(
            horizontal: kStatusBarInnerHorizontalPadding,
          ),
          child: Row(
            children: <Widget>[
              _statusItem(kPreviewTimeLabel, kPreviewTimeValue),
              _statusItem(kPreviewScoreLabel, kPreviewScoreValue),
              _statusItem(kPreviewStageLabel, kPreviewStageValue),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget _statusItem(String label, String value) {
  return Expanded(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: kStatusBarLabelColor,
            fontSize: kStatusBarLabelFontSize,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: kStatusBarLabelGap),
        Text(
          value,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: kStatusBarValueColor,
            fontSize: kStatusBarValueFontSize,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

Widget _unlockButtons() {
  return Align(
    alignment: kUnlockAlignment,
    child: Padding(
      padding: EdgeInsets.only(
        left: kUnlockLeft,
        right: kUnlockRight,
        bottom: kUnlockBottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            kUnlockIntroText,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: kUnlockCaptionColor,
              fontSize: kUnlockIntroFontSize,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: kUnlockIntroBottomGap),
          _unlockButton(
            kUnlockDisabledCaption,
            kUnlockDisabledBackground,
            kUnlockDisabledForeground,
            kUnlockDisabledElevation,
          ),
          SizedBox(height: kUnlockPairGap),
          _unlockButton(
            kUnlockEnabledCaption,
            kUnlockEnabledBackground,
            kUnlockEnabledForeground,
            kUnlockEnabledElevation,
          ),
        ],
      ),
    ),
  );
}

Widget _unlockButton(
  String caption,
  Color background,
  Color foreground,
  double elevation,
) {
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Text(
        caption,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: kUnlockCaptionColor,
          fontSize: kUnlockCaptionFontSize,
          fontWeight: FontWeight.w700,
        ),
      ),
      SizedBox(height: kUnlockCaptionGap),
      Material(
        color: background,
        elevation: elevation,
        borderRadius: BorderRadius.circular(kUnlockButtonRadius),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            debugPrint('預覽：' + caption + ' / ' + kUnlockButtonLabel);
          },
          child: Container(
            width: kUnlockButtonWidth,
            height: kUnlockButtonHeight,
            alignment: Alignment.center,
            child: Text(
              kUnlockButtonLabel,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: foreground,
                fontSize: kUnlockButtonFontSize,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

Widget _clueFab() {
  return Align(
    alignment: kClueFabAlignment,
    child: Padding(
      padding: EdgeInsets.only(
        right: kClueFabRight,
        bottom: kClueFabBottom,
      ),
      child: Material(
        color: kClueFabBackground,
        elevation: kClueFabElevation,
        shape: CircleBorder(),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            debugPrint('預覽：' + kClueFabLabel);
          },
          child: Container(
            width: kClueFabSize,
            height: kClueFabSize,
            alignment: Alignment.center,
            padding: EdgeInsets.all(kClueFabInnerPadding),
            child: Text(
              kClueFabLabel,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: kClueFabForeground,
                fontSize: kClueFabFontSize,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
