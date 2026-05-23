import 'dart:developer';
import 'package:app_links/app_links.dart';
import 'package:get/get.dart';

class DeepLinkService {

  final AppLinks _appLinks = AppLinks();

  void init() {

    /// when app already running
    _appLinks.uriLinkStream.listen((uri) {

      _handleLink(uri);

    }, onError: (err) {
      log("link error $err");
    });

    /// when app opened from killed state
    _appLinks.getInitialAppLink().then((uri) {

      if (uri != null) {
        _handleLink(uri);
      }

    });

  }

  void _handleLink(Uri uri) {

    log("Deep link: $uri");

    if (uri.pathSegments.contains("post")) {

      final id = uri.pathSegments.last;

      Get.toNamed("/postDetail", arguments: id);

    }

  }
}
