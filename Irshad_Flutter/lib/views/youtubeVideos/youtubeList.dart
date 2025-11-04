import 'package:flutter/material.dart';
import 'package:my_irsad_template_last/contant.dart';
import 'package:my_irsad_template_last/providers/VideoProvider.dart';
import 'package:my_irsad_template_last/views/youtubeVideos/youtubeVideoItem.dart';
import 'package:provider/provider.dart';

class YoutubelistVideos extends StatefulWidget {
  const YoutubelistVideos({super.key});

  @override
  State<YoutubelistVideos> createState() => _YoutubelistVideosState();
}

class _YoutubelistVideosState extends State<YoutubelistVideos> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final storeProvider = Provider.of<Videoprovider>(context, listen: false);
      storeProvider.getAllVideos();
    });
  }

  @override
  Widget build(BuildContext context) {
    final _youtubeProvider = Provider.of<Videoprovider>(context);
    print(_youtubeProvider.videos);
    return SafeArea(
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              centerTitle: true,
              pinned: true,
              title: Text(
                'Irsad TV',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w400),
              ),
              backgroundColor: Colors.white,
            ),

            SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                return Youtubevideoitem(video: _youtubeProvider.videos[index]);
              }, childCount: _youtubeProvider.videos.length),
            ),
          ],
        ),
      ),
    );
  }
}
