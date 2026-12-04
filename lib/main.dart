import 'package:flutter/material.dart';
import 'package:flutter_geogame/bloc/caches_bloc.dart';
import 'package:flutter_geogame/bloc/mapbox_bloc.dart';
import 'package:flutter_geogame/dialogs/enter_code.dart';
import 'package:flutter_geogame/dialogs/select_team.dart';
import 'package:mapbox_gl/mapbox_gl.dart';
import 'package:flutter_geogame/ui_playground_screen.dart';
import 'package:flutter_geogame/widgets/map.dart';

void main() => runApp(new MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: MapWidget(), debugShowCheckedModeBanner: false);
  }
}

class MapWidget extends StatefulWidget {
  @override
  _MapWidgetState createState() => _MapWidgetState();
}

class _MapWidgetState extends State<MapWidget> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  SelectTeam _selectTeam = SelectTeam();
  CodeDialog _codeDialog = CodeDialog();
  MapboxBloc _mapboxBloc = MapboxBloc();
  CachesBloc _cachesBloc = CachesBloc();

  void _onUseFirebaseChanged(bool useFirebase) {
    _cachesBloc.useFirebase = useFirebase;
    setState(() {});
    ScaffoldState scaffold = _scaffoldKey.currentState;
    if (scaffold == null) {
      return;
    }
    String message =
        useFirebase ? '已改用 Firebase（caches）' : '已載入本地港島示範路線';
    scaffold.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        key: _scaffoldKey,
        appBar: _appBar(context),
        body: Center(
          child: MapHolder(),
        ));
  }

  AppBar _appBar(BuildContext context) {
    bool useFirebase = _cachesBloc.useFirebase;
    return AppBar(
      title: RichText(
          text: TextSpan(
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              children: <TextSpan>[
            TextSpan(text: 'GEO', style: TextStyle(color: Colors.greenAccent)),
            TextSpan(
              text: 'GAME',
            )
          ])),
      actions: <Widget>[
        IconButton(
          icon: Icon(Icons.gps_fixed), // explore
          onPressed: () {
            if (_mapboxBloc.mapboxOptions.myLocationTrackingMode ==
                MyLocationTrackingMode.Tracking) {
              _mapboxBloc.myTrackingMode = MyLocationTrackingMode.TrackingGPS;
            } else {
              _mapboxBloc.myTrackingMode = MyLocationTrackingMode.Tracking;
            }
          },
        ),
        IconButton(
          icon: Icon(Icons.group_add),
          onPressed: () {
            selectTeamDialog(context);
          },
        ),
        IconButton(
          icon: Icon(Icons.vpn_key),
          onPressed: () {
            codeDialog(context);
          },
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              useFirebase ? 'Firebase' : '本地',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        Tooltip(
          message: useFirebase ? '而家用緊 Firebase' : '而家用緊本地港島示範路線',
          child: Switch(
            value: useFirebase,
            onChanged: _onUseFirebaseChanged,
            activeColor: Colors.greenAccent,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: Colors.white38,
          ),
        ),
        Tooltip(
          message: '睇下版面，唔會改到地圖',
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (BuildContext playgroundContext) {
                    return UiPlaygroundScreen();
                  },
                ),
              );
            },
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    'UI 預覽',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> codeDialog(BuildContext context) async {
    _codeDialog.show(context);
  }

  Future<void> selectTeamDialog(BuildContext context) async {
    _selectTeam.selectTeamDialog(context);
  }
}
