import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class ChatImageViewerScreen extends StatelessWidget {
  const ChatImageViewerScreen({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.8;
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: const AmansiAppBar(),
      body: Center(
        child: AmansiImageGallery(urls: [url], height: height, borderRadius: 0),
      ),
    );
  }
}
