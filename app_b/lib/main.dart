import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const AppB());
}

class AppB extends StatefulWidget {
  const AppB({super.key});

  @override
  State<AppB> createState() => _AppBState();
}

class _AppBState extends State<AppB> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final AppLinks _appLinks;

  @override
  void initState() {
    super.initState();
    _appLinks = AppLinks();
    _initDeepLinks();
  }

  Future<void> _initDeepLinks() async {
    // Handle the link that launched the app (cold start).
    final initialUri = await _appLinks.getInitialLink();
    if (initialUri != null) {
      _handleUri(initialUri);
    }

    // Handle links while app is already running (warm start / singleTop).
    _appLinks.uriLinkStream.listen(_handleUri);
  }

  void _handleUri(Uri uri) {
    final routeName = uri.toString();
    _navigatorKey.currentState?.pushNamedAndRemoveUntil(
      routeName,
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'App B',
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      onGenerateRoute: _onGenerateRoute,
      initialRoute: '/',
    );
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    final name = settings.name ?? '/';

    if (name == '/' || name.isEmpty) {
      return MaterialPageRoute<void>(
        builder: (_) => const AppBHomeScreen(),
        settings: settings,
      );
    }

    final uri = Uri.tryParse(name);
    if (uri == null) {
      return MaterialPageRoute<void>(
        builder: (_) => const DestinationScreen(
          title: 'Invalid Link',
          description: 'The incoming route could not be parsed.',
          color: Colors.redAccent,
        ),
      );
    }

    return MaterialPageRoute<void>(
      builder: (_) => _destinationFromUri(uri),
      settings: settings,
    );
  }

  Widget _destinationFromUri(Uri uri) {
    if (uri.scheme != 'appb' || uri.host != 'open') {
      return DestinationScreen(
        title: 'Unsupported Link',
        description: 'Received: $uri',
        color: Colors.orange,
      );
    }

    final segments = uri.pathSegments;
    if (segments.isEmpty) {
      return const DestinationScreen(
        title: 'App B Home',
        description: 'Opened App B through deep link.',
        color: Colors.teal,
      );
    }

    final first = segments.first;

    if (first == 'custom') {
      final title = uri.queryParameters['title']?.trim();
      return DestinationScreen(
        title: title == null || title.isEmpty ? 'Custom Title Missing' : title,
        description: 'Route: $uri',
        color: Colors.purple,
      );
    }

    if (first == 'list' && segments.length > 1) {
      final listId = segments[1];
      return DestinationScreen(
        title: 'List Screen $listId',
        description: 'Opened from App A list item.',
        color: Colors.indigo,
      );
    }

    return DestinationScreen(
      title: '${first[0].toUpperCase()}${first.substring(1)} Screen',
      description: 'Route: $uri',
      color: Colors.green,
    );
  }
}

class AppBHomeScreen extends StatelessWidget {
  const AppBHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DestinationScreen(
      title: 'App B Home',
      description: 'Waiting for deep links from App A...',
      color: Colors.teal,
    );
  }
}

class DestinationScreen extends StatelessWidget {
  const DestinationScreen({
    super.key,
    required this.title,
    required this.description,
    required this.color,
  });

  final String title;
  final String description;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: color,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            description,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ),
    );
  }
}
