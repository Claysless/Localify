import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class SettingsProvider extends ChangeNotifier {
  late String? local_directory;
  late String? player_image;

  Future<void> init() async {
    var settings = await Hive.openBox('settings');

    local_directory = settings.get("local_folder");
    if (local_directory == null)
      local_directory = "No folder selected";

    player_image = settings.get("player_image");
    if (player_image == null)
      player_image = "none";



  }
}