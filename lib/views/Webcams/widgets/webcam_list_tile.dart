import 'package:agromate/models/webcam.dart';
import 'package:agromate/views/WebcamViewer/webcam_viewer_view.dart';
import 'package:flutter/material.dart';

class WebcamListTile extends StatelessWidget {
  final Webcam webcam;

  const WebcamListTile({super.key, required this.webcam});

  static const containerSize = 40.0;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => WebcamViewerView(webcamID: webcam.id),
          ),
        );
      },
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
            const Icon(Icons.remove_red_eye, color: Colors.grey, size: 24.0),
          ],
        ),
      ),
    );
  }
}
