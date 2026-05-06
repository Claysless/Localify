import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:youtube_api_client/youtube_api.dart';
import '../components/list_items.dart';
import '../components/secondary_navigation_bar2.dart';
import '../models/audiohandler_provider.dart';
import '../models/youtube_api.dart';

List<String> list = <String>['Video', 'Channel', 'Playlist'];

class SearchPage extends StatefulWidget {
  late List<ApiResult> videoResult = [];

  SearchPage({required this.videoResult, super.key});

  @override
  State<SearchPage> createState() => _SearchPage();
}

class _SearchPage extends State<SearchPage> {
  String dropdownValue = list.first;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const Text("SEARCH"),
        centerTitle: true,
      ),
      // drawer: MyDrawer(),
      body: Consumer<AudiohandlerProvider>(
          builder: (context, audioprovider, child) {
        return Column(
// crossAxisAlignment: CrossAxisAlignment.center,
//         mainAxisAlignment: MainAxisAlignment.center,
//         mainAxisSize: MainAxisSize.max,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: SearchBar(
                padding: const WidgetStatePropertyAll<EdgeInsets>(
                    EdgeInsets.symmetric(horizontal: 16.0)),
                leading: const Icon(Icons.search),
                trailing: <Widget>[
                  DropdownButton<String>(
                    value: dropdownValue,
                    icon: Icon(Icons.list),
                    // icon: const Icon(Icons.list),
                    elevation: 16,
                    style: const TextStyle(color: Colors.white),
                    underline: Container(
                      height: 2,
                      color: Colors.white,
                    ),
                    onChanged: (String? value) {
                      // This is called when the user selects an item.
                      setState(() {
                        print(value);
                        dropdownValue = value!;
                      });
                    },
                    items: list.map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                  ),
                ],
                onSubmitted: (value) async {
                  final List<ConnectivityResult> connectivityResult = await (Connectivity().checkConnectivity());
                  var yt_key = await Hive.openBox('yt_key');

                  if (connectivityResult.contains(ConnectivityResult.none)) {
                    await showDialog<void>(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          title: const Text('No Internet Connection detected!'),
                          content: Text('Please enable Wifi/Mobile Data to proceed!'),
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
                   else if (yt_key.get("key") == null) {
                    await showDialog<void>(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          title: const Text('No API Key detected'),
                          content: Text('Go to settings and add the API Key!'),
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
                  } else {
                    String key = yt_key.get("key");
                    List<ApiResult> Result = [];
                    await Youtube_Api(value, dropdownValue, key).then((value) {
                      Result = value;
                    });

                    setState(() {
                      widget.videoResult = Result;
                    });

                    // Navigator.pop(context);
                    // Navigator.push(
                    //   context,
                    //   MaterialPageRoute(
                    //     builder: (context) =>
                    //         Search_Results_Page(videoResult: Result,Type: dropdownValue,),
                    //   ),
                    // );

                    print("hello!");
                  }
                },
              ),
            ),
            if (widget.videoResult.isEmpty) ...[
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(16),
                  margin: EdgeInsets.all(25),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Text("No recommendations \n implemented yet! \n",
                      //   overflow: TextOverflow.fade,
                      //   style: TextStyle(fontWeight: FontWeight.bold, fontSize: 30),
                      // ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  children: widget.videoResult
                      .map<Widget>((item) => ListItems(
                            obj: item,
                          ))
                      .toList(),
                ),
              ),
            ],
            // DropdownButton<String>(
            //   value: dropdownValue,
            //   // icon: const Icon(Icons.list),
            //   elevation: 16,
            //   style: const TextStyle(color: Colors.white),
            //   underline: Container(
            //     height: 2,
            //     color: Colors.white,
            //   ),
            //   onChanged: (String? value) {
            //     // This is called when the user selects an item.
            //     setState(() {
            //       print(value);
            //       dropdownValue = value!;
            //     });
            //   },
            //   items: list.map<DropdownMenuItem<String>>((String value) {
            //     return DropdownMenuItem<String>(
            //       value: value,
            //       child: Text(value),
            //     );
            //   }).toList(),
            // ),

            // TextField(
            //   onSubmitted: (value) async {
            //   var yt_key =  await Hive.openBox('yt_key');
            //   if(yt_key.get("key") == null){
            //     await showDialog<void>(
            //       context: context,
            //       builder: (BuildContext context) {
            //         return AlertDialog(
            //           title: const Text('No API Key detected'),
            //           content: Text(
            //               'Go to settings and add the API Key!'),
            //           actions: <Widget>[
            //             TextButton(
            //               onPressed: () {
            //                 Navigator.pop(context);
            //               },
            //               child: const Text('OK'),
            //             ),
            //           ],
            //         );
            //       },
            //     );
            //   }
            //   else{
            //     String key = yt_key.get("key");
            //     YoutubeApi ytApi = new YoutubeApi(key);
            //     List<ApiResult> apiResult = [];
            //     String query = value;
            //     var Type;
            //     if(dropdownValue == "Playlist"){
            //      Type = ResultType.playlist;
            //     }
            //     else if(dropdownValue == "Channel"){
            //       Type = ResultType.channel;
            //     }
            //     else{
            //       Type = ResultType.video;
            //     }
            //     apiResult = await ytApi.search(
            //       query,
            //       options: SearchOptions(
            //         type: [Type],
            //         maxResults: 25,
            //       ),
            //     );
            //     Navigator.pop(context);
            //             Navigator.push(
            //               context,
            //               MaterialPageRoute(
            //                 builder: (context) =>
            //                     Search_Results_Page(videoResult: apiResult,Type: dropdownValue,),
            //               ),
            //             );
            //
            //
            //     print("hello!");
            //
            //
            //   }
            //
            // },),

            // Flexible(
            //   child: Container(
            //     // width:  250,
            //     // height: 250,
            //     child: ListView.builder(
            //       itemCount: widget.trendingMusicVideos.length,
            //       itemBuilder: (context, index) {
            //           Video video = widget.trendingMusicVideos[index];
            //           return ListTile(
            //             title: Text(video.title!),
            //             subtitle: Text(video.channelName!),
            //             leading: Image.network(video.thumbnails!.first.url!),
            //             onTap: () => dialogBuilder(context, video, audioprovider),
            //           );
            //       },
            //     ),
            //   ),
            // ),
          ],
        );
      }),
      bottomNavigationBar: MyNavBar2(),
    );
  }
}
