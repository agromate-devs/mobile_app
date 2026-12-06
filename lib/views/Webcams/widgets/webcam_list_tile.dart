import 'package:agromate/models/webcam.dart';
import 'package:agromate/views/WebcamViewer/webcam_viewer_view.dart';
import 'package:flutter/material.dart';

class WebcamListTile extends StatelessWidget {
  final Webcam webcam;

  // False without the permission to watch the stream: the tile isn't tappable
  final bool canOpen;

  const WebcamListTile({super.key, required this.webcam, this.canOpen = true});

  static const containerSize = 40.0;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: canOpen
          ? () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => WebcamViewerView(webcamID: webcam.id),
                ),
              );
            }
          : null,
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: containerSize,
              height: containerSize,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.videocam,
                size: 30,
                color: Color(0xFF28C789),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                webcam.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E3A5F),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (canOpen)
              const Icon(Icons.remove_red_eye, color: Colors.grey, size: 24.0),
          ],
        ),
      ),
    );
  }
}
