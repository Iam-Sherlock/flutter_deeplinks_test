import 'dart:io';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const AppA());
}

class AppA extends StatelessWidget {
  const AppA({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App A',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const AppAHomeScreen(),
    );
  }
}

class AppAHomeScreen extends StatelessWidget {
  const AppAHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('App A - Deep Link Sender')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Open one sender screen below. Each screen has a different AppBar '
            'color and multiple links into App B.',
          ),
          const SizedBox(height: 12),
          _entryCard(
            context,
            title: 'Red Sender Screen',
            color: Colors.red,
            screen: const SenderScreen(
              title: 'Red Sender Screen',
              appBarColor: Colors.red,
              targets: [
                TargetItem('Open B: Home', 'appb://open/home'),
                TargetItem('Open B: Offers', 'appb://open/offers'),
                TargetItem('Open B: Profile', 'appb://open/profile'),
              ],
            ),
          ),
          _entryCard(
            context,
            title: 'Green Sender Screen',
            color: Colors.green,
            screen: const SenderScreen(
              title: 'Green Sender Screen',
              appBarColor: Colors.green,
              targets: [
                TargetItem('Open B: List 1', 'appb://open/list/1'),
                TargetItem('Open B: List 2', 'appb://open/list/2'),
                TargetItem('Open B: List 3', 'appb://open/list/3'),
              ],
            ),
          ),
          _entryCard(
            context,
            title: 'Blue Sender Screen',
            color: Colors.blue,
            screen: const SenderScreen(
              title: 'Blue Sender Screen',
              appBarColor: Colors.blue,
              targets: [
                TargetItem('Open B: Payments', 'appb://open/payments'),
                TargetItem('Open B: Cart', 'appb://open/cart'),
                TargetItem('Open B: Settings', 'appb://open/settings'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _entryCard(
    BuildContext context, {
    required String title,
    required Color color,
    required Widget screen,
  }) {
    return Card(
      child: ListTile(
        title: Text(title),
        leading: CircleAvatar(backgroundColor: color),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
        },
      ),
    );
  }
}

class SenderScreen extends StatefulWidget {
  const SenderScreen({
    super.key,
    required this.title,
    required this.appBarColor,
    required this.targets,
  });

  final String title;
  final Color appBarColor;
  final List<TargetItem> targets;

  @override
  State<SenderScreen> createState() => _SenderScreenState();
}

class _SenderScreenState extends State<SenderScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: widget.appBarColor,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Tap a list item to deep link into App B:'),
          const SizedBox(height: 8),
          ...widget.targets.map(
            (item) => Card(
              child: ListTile(
                title: Text(item.label),
                subtitle: Text(item.uriString),
                onTap: () =>
                    DeepLinkLauncher.open(context, Uri.parse(item.uriString)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          const Text('Send text to App B custom screen title'),
          const SizedBox(height: 8),
          TextField(
            controller: _controller,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: 'Example: Hello from App A',
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () async {
              final text = _controller.text.trim();
              if (text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please type some text first.')),
                );
                return;
              }
              final uri = Uri(
                scheme: 'appb',
                host: 'open',
                path: '/custom',
                queryParameters: {'title': text},
              );
              await DeepLinkLauncher.open(context, uri);
            },
            child: const Text('Open App B Custom Screen'),
          ),
        ],
      ),
    );
  }
}

class TargetItem {
  const TargetItem(this.label, this.uriString);
  final String label;
  final String uriString;
}

class DeepLinkLauncher {
  static final Uri _androidFallback = Uri.parse(
    'https://play.google.com/store/apps/details?id=in.amazon.mShop.android.shopping',
  );
  static final Uri _iosFallback = Uri.parse(
    'https://apps.apple.com/us/app/amazon-shopping/id297606951',
  );

  static Future<void> open(BuildContext context, Uri deepLink) async {
    try {
      final launched = await launchUrl(
        deepLink,
        mode: LaunchMode.externalApplication,
      );
      if (launched) {
        return;
      }
    } catch (_) {}

    final fallback = Platform.isIOS ? _iosFallback : _androidFallback;
    await launchUrl(fallback, mode: LaunchMode.externalApplication);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('App B not found. Opened store/app fallback instead.'),
        ),
      );
    }
  }
}

