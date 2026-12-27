// The replacement package is not available on the oldest supported Flutter.
// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:social_share_plugin/social_share_plugin.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => const MaterialApp(home: HomePage());
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _status = 'Choose what to share';

  Future<void> _showPlatformName() async {
    final name = await getPlatformName();
    if (mounted) setState(() => _status = 'Platform Name: $name');
  }

  Future<void> _share(Future<ShareResult> Function() share) async {
    final result = await share();
    if (mounted) setState(() => _status = '$result');
  }

  Future<void> _shareImage(
    Future<ShareResult> Function(String path) share,
  ) async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image != null) await _share(() => share(image.path));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SocialSharePlugin Example')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            Text(_status, textAlign: TextAlign.center),
            ElevatedButton(
              onPressed: _showPlatformName,
              child: const Text('Get Platform Name'),
            ),
            ElevatedButton(
              onPressed: () => _share(
                () => shareToFeedFacebookLink(url: 'https://flutter.dev'),
              ),
              child: const Text('Share Link to Facebook'),
            ),
            ElevatedButton(
              onPressed: () =>
                  _shareImage((path) => shareToFeedFacebook(path: path)),
              child: const Text('Share Image to Facebook'),
            ),
            ElevatedButton(
              onPressed: () => _share(
                () => shareToTwitterLink(
                  url: 'https://flutter.dev',
                  text: r'test #, & and $',
                ),
              ),
              child: const Text('Share Link to X'),
            ),
            ElevatedButton(
              onPressed: () =>
                  _shareImage((path) => shareToFeedInstagram(path: path)),
              child: const Text('Share Image to Instagram'),
            ),
          ],
        ),
      ),
    );
  }
}
