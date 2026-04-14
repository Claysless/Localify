

import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/getDownload_mp4.dart';
import '../models/get_song_offline.dart';

Future<void> dialog_mp3_mp4(context,video_id){
  return   showDialog<void>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('Choose what type to download'),
        actions: <Widget>[
          TextButton(
            style: TextButton.styleFrom(
              textStyle: Theme.of(context).textTheme.labelLarge,
              foregroundColor:
              Theme.of(context).colorScheme.inversePrimary,
            ),
            child: const Text('MP4'),
            onPressed: () async {
              bool success = false;
              late String error;
              var settings = await Hive.openBox('settings');
              String? folder = settings.get("local_folder");

              if(folder == null){

                await showDialog<void>(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      title: const Text('No folder selected!'),
                      content: Text(
                          'Go to settings and add the folder location!'),
                      actions: <Widget>[
                        TextButton(
                          onPressed: () {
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

                if (await Permission.manageExternalStorage.request().isGranted) {
                  // Either the permission was already granted before or the user just granted it.
                  try {
                    showDialog<void>(
                      context: context,
                      builder: (BuildContext context) {
                        String loading = "Initializating...";
                        double? value;
                        bool init = true;
                        return StatefulBuilder(
                          builder: (context, setState) {
                            // Start download in a separate async task
                            if(init){
                              () async {
                                try {
                                  setState(() {
                                    loading = "Downloading...";
                                    value = null; // Indeterminate
                                  });

                                  await getDownload_mp4(video_id, folder);

                                  setState(() {
                                    loading = "Done!";
                                    value = 1.0;
                                  });

                                  // // Auto-dismiss after completion
                                  // await Future.delayed(Duration(seconds: 1));
                                  // Navigator.pop(context);
                                } catch (e) {
                                  setState(() {
                                    loading = "Failed!";
                                    value = 0.0;
                                  });
                                  await Future.delayed(Duration(seconds: 2));
                                  Navigator.pop(context);
                                }
                              }(); // Immediately invoke async function

                              init = false;

                            }

                            return AlertDialog(
                              title: Text(loading),
                              content: LinearProgressIndicator(value: value),
                              actions: [
                                if (value != null)...[
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: Text('OK'),
                                  ),
                                ],
                              ],
                            );

                          },);


                      },
                    );


                    success = true;
                  }
                  catch(e){
                    success = false;
                    error = e.toString();
                  }
                }



              }
            },
          ),
          TextButton(
            style: TextButton.styleFrom(
              textStyle: Theme.of(context).textTheme.labelLarge,
              foregroundColor:
              Theme.of(context).colorScheme.inversePrimary,
            ),
            child: const Text('MP4 and MP3'),
            onPressed: () async {
              bool success = false;
              late String error;
              var settings = await Hive.openBox('settings');
              String? folder = settings.get("local_folder");

              if(folder == null){

                await showDialog<void>(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      title: const Text('No folder selected!'),
                      content: Text(
                          'Go to settings and add the folder location!'),
                      actions: <Widget>[
                        TextButton(
                          onPressed: () {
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


                if (await Permission.manageExternalStorage.request().isGranted) {
                  // Either the permission was already granted before or the user just granted it.
                  try {
                    showDialog<void>(
                      context: context,
                      builder: (BuildContext context) {
                        String loading = "Initializating...";
                        double? value;
                        bool init = true;
                        return StatefulBuilder(
                          builder: (context, setState) {
                            // Start download in a separate async task
                            if(init){
                              () async {
                                try {
                                  setState(() {
                                    loading = "Downloading...";
                                    value = null; // Indeterminate
                                  });

                                  await getDownload_mp4(video_id, folder,true);

                                  setState(() {
                                    loading = "Done!";
                                    value = 1.0;
                                  });

                                  // // Auto-dismiss after completion
                                  // await Future.delayed(Duration(seconds: 1));
                                  // Navigator.pop(context);
                                } catch (e) {
                                  setState(() {
                                    loading = "Failed!";
                                    value = 0.0;
                                  });
                                  await Future.delayed(Duration(seconds: 2));
                                  Navigator.pop(context);
                                }
                              }(); // Immediately invoke async function

                              init = false;

                            }

                            return AlertDialog(
                              title: Text(loading),
                              content: LinearProgressIndicator(value: value),
                              actions: [
                                if (value != null)...[
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: Text('OK'),
                                  ),
                                ],
                              ],
                            );

                          },);


                      },
                    );


                    success = true;
                  }
                  catch(e){
                    success = false;
                    error = e.toString();
                  }
                }



              }
            },
          ),
          TextButton(
            style: TextButton.styleFrom(
              textStyle: Theme.of(context).textTheme.labelLarge,
              foregroundColor: Theme.of(context).colorScheme.inversePrimary,
            ),
            child: const Text('MP3'),
            onPressed: () async {
              bool success = false;
              late String error;
              var settings = await Hive.openBox('settings');
              String? folder = settings.get("local_folder");

              if(folder == null){

                await showDialog<void>(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      title: const Text('No folder selected!'),
                      content: Text(
                          'Go to settings and add the folder location!'),
                      actions: <Widget>[
                        TextButton(
                          onPressed: () {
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

                if (await Permission.manageExternalStorage.request().isGranted) {
                  // Either the permission was already granted before or the user just granted it.
                  try {
                    showDialog<void>(
                      context: context,
                      builder: (BuildContext context) {
                        String loading = "Initializating...";
                        double? value;
                        bool init = true;
                        return StatefulBuilder(
                          builder: (context, setState) {
                            // Start download in a separate async task
                            if(init){
                            () async {
                              try {
                                setState(() {
                                  loading = "Downloading...";
                                  value = null; // Indeterminate
                                });

                                await getDownloadUrlOffline(video_id, folder);

                                setState(() {
                                  loading = "Done!";
                                  value = 1.0;
                                });

                                // // Auto-dismiss after completion
                                // await Future.delayed(Duration(seconds: 1));
                                // Navigator.pop(context);
                              } catch (e) {
                                setState(() {
                                  loading = "Failed!";
                                  value = 0.0;
                                });
                                await Future.delayed(Duration(seconds: 2));
                                Navigator.pop(context);
                              }
                            }(); // Immediately invoke async function

                              init = false;

                            }

                            return AlertDialog(
                              title: Text(loading),
                              content: LinearProgressIndicator(value: value),
                              actions: [
                                if (value != null)...[
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text('OK'),
                                ),
                                ],
                              ],
                            );

                        },);


                      },
                    );


                    success = true;
                  }
                  catch(e){
                    success = false;
                    error = e.toString();
                  }
                }



              }

            },
          ),
        ],
      );
    },
  );
}