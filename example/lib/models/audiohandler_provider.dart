import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:audio_service_example/models/parse_duration.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:rxdart/rxdart.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

import 'common.dart';
import 'audiohandler.dart';

class AudiohandlerProvider extends ChangeNotifier {
  late AudioPlayerHandler audioHandler;
  late MediaItem last_played_song;
  var initplaylist = false;
  late MediaItem tempSong;
  // THIS THINKS SHOULD BE ELSEWHERE!!!
  var yt_explode_down = false;
  bool related_videos = false;

  Stream<Duration> get _bufferedPositionStream => audioHandler.playbackState
      .map((state) => state.bufferedPosition)
      .distinct();
  Stream<Duration?> get _durationStream =>
      audioHandler.mediaItem.map((item) => item?.duration).distinct();
  Stream<PositionData> get positionDataStream =>
      Rx.combineLatest3<Duration, Duration, Duration?, PositionData>(
          AudioService.position,
          _bufferedPositionStream,
          _durationStream,
              (position, bufferedPosition, duration) => PositionData(
              position, bufferedPosition, duration ?? Duration.zero));



  Future<RelatedVideosList> getrelatedVideos(videoId) async {
    var yt = YoutubeExplode();
    var video = await yt.videos.get(videoId);
    var relatedVideos = await yt.videos.getRelatedVideos(video); // video must be a Video instance.
    for (var vid in relatedVideos!){
      print(vid);
      print("*****************************************************************");
    }
    // print(relatedVideos); //prints the list of related videos
    return relatedVideos;

  }


  Future<void> update_last_song_played() async {
    var last_played_hive;

    String song_id = "";
    if(audioHandler.mediaItem.value != null){

      if (await File(audioHandler.mediaItem.value!.id).exists()) {
        last_played_hive =  await Hive.openBox('last_played');

      }

      last_played_song = audioHandler.mediaItem.value!;
      song_id = audioHandler.mediaItem.value!.id;

      last_played_hive.put("key",song_id);

    }

  }


  void related_videos_toggle(){
    if(related_videos){
      related_videos = false;
    }
    else{
      related_videos = true;
    }
    notifyListeners();
  }




}