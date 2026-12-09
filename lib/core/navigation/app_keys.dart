import 'package:flutter/material.dart';

/// Global keys that let non-widget code (e.g. push-notification handlers)
/// navigate or show snackbars without holding a BuildContext.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();
