import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/netlify_service.dart';

class DeployScreen extends StatefulWidget {
  const DeployScreen({super.key});

  @override
  State<DeployScreen> createState() => _DeployScreenState();
}

class _DeployScreenState extends State<DeployScreen> {
  final _tokenController = TextEditingController();
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();

  bool _loading = false;
  String? _siteUrl;
  String? _siteId;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadToken();
  }

  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _tokenController.text = prefs.getString('netlify_token') ?? '';
  }

  Future<void> _saveToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('netlify_token', _tokenController.text.trim());
  }

  Future<void> _deploy() async {
    if (_tokenController.text.trim().isEmpty || _codeController.text.trim().isEmpty) {
      setState(() => _error = 'أدخل المفتاح والكود أولًا');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _siteUrl = null;
    });
    try {
      await _saveToken();
      final result = await NetlifyService.deploySite(
        token: _tokenController.text.trim(),
        htmlContent: _codeController.text,
      );
      setState(() {
        _siteUrl = result['ssl_url'] ?? result['url'];
        _siteId = result['site_id'] ?? result['id'];
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _rename() async {
    if (_siteId == null || _nameController.text.trim().isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await NetlifyService.renameSite(
        token: _tokenController.text.trim(),
        siteId: _siteId!,
        newName: _nameController.text.trim(),
      );
      setState(() {
        _siteUrl = result['ssl_url'] ?? result['url'];
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Zoro NT AI')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('مفتاح Netlify (Personal Access Token)', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _tokenController,
              obscureText: true,
              decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'nfp_...'),
            ),
            const SizedBox(height: 20),
            const Text('كود موقعك (HTML)', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _codeController,
              maxLines: 10,
              decoration: const InputDecoration(border: OutlineInputBorder(), hintText: '<html>...</html>'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loading ? null : _deploy,
              child: _loading ? const CircularProgressIndicator() : const Text('نشر الموقع 🚀'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            if (_siteUrl != null) ...[
              const SizedBox(height: 20),
              const Divider(),
              const Text('✅ موقعك جاهز:', style: TextStyle(fontWeight: FontWeight.bold)),
              SelectableText(_siteUrl!, style: const TextStyle(color: Colors.teal)),
              const SizedBox(height: 16),
              const Text('غيّر اسم الرابط:'),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'my-site-name'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(onPressed: _rename, child: const Text('تغيير')),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
