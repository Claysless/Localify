// ignore_for_file: public_member_api_docs

// This example demonstrates a playlist with repeat/shuffle functionality.
//
// To run this example, use:
//
// flutter run -t lib/main.dart

import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_service_example/models/common.dart';
import 'package:audio_service_example/pages/mainpage.dart';
import 'package:audio_service_example/themes/dark_mode.dart';
import 'package:audio_service_example/themes/theme_provider.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';
import 'package:rxdart/rxdart.dart';

import 'models/audiohandler_impl.dart';
import 'components/control_buttons.dart';
import 'models/audiohandler.dart';
import 'models/audiohandler_provider.dart';
import 'models/settings_provider.dart';

// You might want to provide this using dependency injection rather than a
// global variable.
late AudioPlayerHandler audioHandler;
bool? theme_darkmode;
bool init = true;

Future<void> main() async {
  await Hive.initFlutter();
  var settings = await Hive.openBox('settings');
  theme_darkmode = settings.get("theme_darkmode");

  if (theme_darkmode == null){
    theme_darkmode = true;
  }

  audioHandler = await AudioService.init(
    builder: () => AudioPlayerHandlerImpl(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.ryanheise.myapp.channel.audio',
      androidNotificationChannelName: 'Audio playback',
      androidNotificationOngoing: true,
    ),
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
        ChangeNotifierProvider(create: (context) => AudiohandlerProvider()),
        ChangeNotifierProvider(create: (context) => SettingsProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

/// The app widget
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {



    return Consumer2<AudiohandlerProvider,SettingsProvider>(builder: (context, _audioHandler,_settings, child) {
      if(init){
        if (theme_darkmode!){
          Provider.of<ThemeProvider>(context, listen: false).themeData = darkMode;
        }
        _audioHandler.audioHandler = audioHandler;
        _settings.init();
        init = false;
      }
      return MaterialApp(
        title: 'Audio Service Demo',
        theme: Provider.of<ThemeProvider>(context).themeData,
        home: const MainScreen(),
      );

    });


  }

}



