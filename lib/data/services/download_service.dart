import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:gallery_saver_plus/gallery_saver.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class DownloadService {
  static final Dio _dio = Dio();

  /// MAIN FUNCTION
  static Future<void> downloadMedia({
    required BuildContext context,
    required String url,
  }) async {
    try {
      _showSnackBar(context, "Downloading started... ⏳");

      /// STORAGE PERMISSION
      final permission = await Permission.storage.request();

      if (!permission.isGranted) {
        //_showSnackBar(context, "Storage permission denied ❌");
        return;
      }

      /// TEMP DIRECTORY
      final dir = await getTemporaryDirectory();

      final savePath =
          "${dir.path}/${DateTime.now().millisecondsSinceEpoch}";

      /// STREAM DOWNLOAD (VERY IMPORTANT FOR VIDEOS)
      final response = await _dio.download(
        url,
        savePath,
        options: Options(
          followRedirects: true,
          receiveTimeout: const Duration(minutes: 10),
        ),
        onReceiveProgress: (received, total) {
          if (total != -1) {
            int progress = ((received / total) * 100).toInt();
            debugPrint("Downloading: $progress%");
          }
        },
      );

      /// Detect file type
      String extension = "jpg";

      final contentType =
      response.headers.value("content-type");

      if (contentType != null) {
        if (contentType.contains("video")) {
          extension = "mp4";
        } else if (contentType.contains("png")) {
          extension = "png";
        }
      }

      final finalPath = "$savePath.$extension";

      /// rename temp file
      await File(savePath).rename(finalPath);

      /// Save to Gallery
      if (extension == "mp4") {
        await GallerySaver.saveVideo(finalPath);
      } else {
        await GallerySaver.saveImage(finalPath);
      }

      _showSnackBar(context, "Download successful ✅");
    } catch (e) {
      debugPrint("Download Error: $e");
     // _showSnackBar(context, "Download failed ❌");
    }
  }

  /// SNACKBAR HELPER
  static void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

}
