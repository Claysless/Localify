import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:audio_service_example/models/audiohandler_provider.dart';
import 'package:audio_service_example/models/settings_provider.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:youtube_api_client/model/youtube_api_result.dart';

import '../components/secondary_navigation_bar2.dart';
import '../models/parse_duration.dart';
import '../models/youtube_api.dart';
import '../themes/theme_provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, _settings, child) {
        return Scaffold(
          backgroundColor: Theme.of(context).colorScheme.surface,
          appBar: AppBar(
            title: const Text("SETTINGS"),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            child: Container(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      border: Border.symmetric(
                        horizontal: BorderSide(
                            color: Theme.of(context).colorScheme.secondary,
                            width: 5),
                      ),
                    ),
                    padding: EdgeInsets.all(16),
                    margin: EdgeInsets.fromLTRB(25, 10, 25, 0),
                    height: 80,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Dark Mode",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        CupertinoSwitch(
                          value:
                              Provider.of<ThemeProvider>(context, listen: false)
                                  .isDarkMode,
                          onChanged: (value) async {
                            Provider.of<ThemeProvider>(context, listen: false)
                                .toggleTheme();
                            var settings = await Hive.openBox('settings');
                            settings.put("theme_darkmode", value);
                          },
                        ),
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.symmetric(
                        horizontal: BorderSide(
                            color: Theme.of(context).colorScheme.secondary,
                            width: 5),
                      ),
                    ),
                    padding: EdgeInsets.all(16),
                    margin: EdgeInsets.fromLTRB(25, 10, 25, 0),
                    height: 90,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Local Folder:  \n" +
                              _settings.local_directory.toString(),
                          overflow: TextOverflow.fade,
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        FloatingActionButton(
                          heroTag: 1,
                          backgroundColor:
                              Theme.of(context).colorScheme.inversePrimary,
                          onPressed: () async {
                            String? result =
                                await FilePicker.getDirectoryPath();
                            if (result != null) {
                              // final SharedPreferences prefs = await SharedPreferences.getInstance();
                              // await prefs.setString('local_directory', result);
                              print(result);

                              var settings = await Hive.openBox('settings');
                              settings.put("local_folder", result);
                              _settings.local_directory = result;
                              setState(() {});
                            }
                          },
                          child: Icon(Icons.folder),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.symmetric(
                        horizontal: BorderSide(
                            color: Theme.of(context).colorScheme.secondary,
                            width: 5),
                      ),
                    ),
                    padding: EdgeInsets.all(16),
                    margin: EdgeInsets.fromLTRB(25, 10, 25, 0),
                    height: 80,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Youtube API",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        FloatingActionButton(
                          heroTag: 2,
                          backgroundColor:
                              Theme.of(context).colorScheme.inversePrimary,
                          onPressed: () async {
                            showDialog<String>(
                              context: context,
                              builder: (BuildContext context) => AlertDialog(
                                title:
                                    const Text('Insert your Youtube API Key'),
                                actions: <Widget>[
                                  TextField(
                                    controller: _controller,
                                    onSubmitted: (String value) async {
                                      final List<ConnectivityResult> connectivityResult = await (Connectivity().checkConnectivity());
                                      if (connectivityResult.contains(ConnectivityResult.none)) {
                                        await showDialog<void>(
                                          context: context,
                                          builder: (BuildContext context) {
                                            return AlertDialog(
                                              title: Text(
                                                  'Please enable Internet to test the key'),
                                              actions: <Widget>[
                                                TextButton(
                                                  onPressed: () {
                                                    Navigator.pop(context);
                                                    Navigator.pop(context);
                                                  },
                                                  child: const Text('OK'),
                                                ),
                                              ],
                                            );
                                          },
                                        );
                                      }
                                      else{
                                        try{
                                          List<ApiResult> Result = [];
                                          await Youtube_Api(value, "hello", value).then((value) {
                                            Result = value;
                                          });
                                          var yt_key = await Hive.openBox('yt_key');
                                          yt_key.put("key", value);
                                          await showDialog<void>(
                                            context: context,
                                            builder: (BuildContext context) {
                                              return AlertDialog(
                                                title: Text(
                                                   'Successful Inserted!'),
                                                actions: <Widget>[
                                                  TextButton(
                                                    onPressed: () {
                                                      Navigator.pop(context);
                                                      Navigator.pop(context);
                                                    },
                                                    child: const Text('OK'),
                                                  ),
                                                ],
                                              );
                                            },
                                          );
                                        }
                                        catch(e){
                                          await showDialog<void>(
                                            context: context,
                                            builder: (BuildContext context) {
                                              return AlertDialog(
                                                title: Text(
                                                    'API Key failed! make sure it is correct and enabled!'),
                                                actions: <Widget>[
                                                  TextButton(
                                                    onPressed: () {
                                                      Navigator.pop(context);
                                                      Navigator.pop(context);
                                                    },
                                                    child: const Text('OK'),
                                                  ),
                                                ],
                                              );
                                            },
                                          );
                                        }



                                      }
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                          child: Icon(Icons.settings),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.symmetric(
                        horizontal: BorderSide(
                            color: Theme.of(context).colorScheme.secondary,
                            width: 5),
                      ),
                    ),
                    padding: EdgeInsets.all(16),
                    margin: EdgeInsets.fromLTRB(25, 10, 25, 0),
                    height: 100,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            "Player Image \n \n"
                                "Currently: " + _settings.player_image!,
                            overflow: TextOverflow.visible,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        FloatingActionButton(
                          heroTag: 3,
                          backgroundColor:
                              Theme.of(context).colorScheme.inversePrimary,
                          onPressed: () async {
                            showDialog<String>(
                              context: context,
                              builder: (BuildContext context) => AlertDialog(
                                title: const Text(
                                    'Insert the path of the image'),
                                actions: <Widget>[
                                  TextField(
                                    controller: _controller,
                                    onSubmitted: (String value) async {
                                      if(await File(value).exists()){
                                      var settings =
                                          await Hive.openBox('settings');
                                      String fallback_image = settings.get("player_image");
                                      fallback_image = "file://" + fallback_image;
                                      settings.put("player_image", value);
                                      _settings.player_image = value;

                                      var local_playlist_description =
                                          await Hive.openBox(
                                              'local_playlist_description');

                                      if (local_playlist_description.keys.isNotEmpty) {
                                        for (var item in local_playlist_description.keys) {
                                          var description = local_playlist_description.get(item);

                                          if (!(await File(Uri.parse(description[3]).toFilePath()).exists() && description[3] != fallback_image))  {

                                            description[3] = "file://" + value;
                                            local_playlist_description.put(item, description);
                                          }


                                        }
                                      }

                                      final current_queue =
                                          Provider.of<AudiohandlerProvider>(
                                                  context,
                                                  listen: false)
                                              .audioHandler
                                              .queue
                                              .value;
                                      final fupdatedQueue = current_queue.map((item) async {
                                        if (!(await File(Uri.parse(item.artUri.toString()).toFilePath()).exists() && item.artUri.toString() != fallback_image)) {
                                          return item.copyWith(
                                              artUri:
                                                  Uri.parse("file://" + value));
                                        }
                                        return item;
                                      }).toList();

                                      final updatedQueue =
                                          await Future.wait(fupdatedQueue);

                                      Provider.of<AudiohandlerProvider>(context,
                                              listen: false)
                                          .audioHandler
                                          .updateQueue(updatedQueue);

                                      await showDialog<void>(
                                        context: context,
                                        builder: (BuildContext context) {
                                          return AlertDialog(
                                            title: const Text(
                                                'Successful Inserted!'),
                                            actions: <Widget>[
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.pop(context);
                                                  Navigator.pop(context);
                                                  setState(() {});
                                                },
                                                child: const Text('OK'),
                                              ),
                                            ],
                                          );
                                        },
                                      );

                                      }
                                      else{
                                        await showDialog<void>(
                                          context: context,
                                          builder: (BuildContext context) {
                                            return AlertDialog(
                                              title: const Text(
                                                  'File not found! fall backing to latest/default.'),
                                              actions: <Widget>[
                                                TextButton(
                                                  onPressed: () {
                                                    Navigator.pop(context);
                                                    Navigator.pop(context);
                                                    setState(() {});
                                                  },
                                                  child: const Text('OK'),
                                                ),
                                              ],
                                            );
                                          },
                                        );
                                      }

                                    },
                                  ),
                                  IconButton(
                                      onPressed: () async {
                                        FilePickerResult? result =
                                            await FilePicker.pickFiles(
                                          type: FileType.custom,
                                          allowedExtensions: ['jpg', 'png',"jpeg","gif"],
                                        );
                                        if (result != null) {
                                          // final SharedPreferences prefs = await SharedPreferences.getInstance();
                                          // await prefs.setString('local_directory', result);
                                          print(result);

                                          String? tempPath =
                                              result.files.single.path;

                                          // Copy to permanent storage
                                          final appDocDir =
                                              await getApplicationDocumentsDirectory();
                                          final newFile = File(
                                              '${appDocDir.path}/${result.files.single.name}');
                                          final savedFile =
                                              await File(tempPath!)
                                                  .copy(newFile.path);

                                          // To delete the file
                                          // final appDocDir = await getApplicationDocumentsDirectory();
                                          // final fileToDelete = File('${appDocDir.path}/your_file_name.txt');
                                          // await fileToDelete.delete();

                                          _controller.text = savedFile.path;
                                          setState(() {});
                                        }
                                      },
                                      icon: Icon(Icons.folder))
                                ],
                              ),
                            );
                          },
                          child: Icon(Icons.settings),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: const MyNavBar2(),
        );
      },
    );
  }
}
