import 'package:youtube_api_client/youtube_api.dart';

Future<List<ApiResult>> Youtube_Api(String value,String dropdownValue,String key) async {
  YoutubeApi ytApi = new YoutubeApi(key);
  List<ApiResult> apiResult = [];
  String query = value;
  var Type;
  if(dropdownValue == "Playlist"){
    Type = ResultType.playlist;
  }
  else if(dropdownValue == "Channel"){
    Type = ResultType.channel;
  }
  else{
    Type = ResultType.video;
  }

  apiResult = await ytApi.search(
    query,
    options: SearchOptions(
      type: [Type],
      maxResults: 25,
    ),
  );

  return apiResult;

}


Future<List<ApiResult>> Getvideos_channel(String key,String channelID) async {
  YoutubeApi ytApi = new YoutubeApi(key,maxResults: 30);
  List<ApiResult> apiResult = [];
  String ID = channelID;

  apiResult = await ytApi.channel(
    ID,
    order: Order.date,
  );

  return apiResult;


}