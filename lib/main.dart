import 'dart:async';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:crop_disease_detector_app/crop_module.dart';
import 'package:pesa_tracker/expense_module.dart';
import 'package:student_management_app/student_module.dart';

import 'identity_api.dart';
import 'hub_splash_screen.dart';

void main() {
  runApp(const HubApp());
}

class HubApp extends StatelessWidget {
  const HubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Hub',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const HubSplashScreen(next: HubScreen()),
    );
  }
}

class HubScreen extends StatefulWidget {
  const HubScreen({super.key});

  @override
  State<HubScreen> createState() => _HubScreenState();
}

class _HubScreenState extends State<HubScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _api = IdentityApi();

  String? _token;
  String? _error;
  bool _loading = false;
  List<Map<String, dynamic>> _profiles = [];

  String _friendlyError(Object error) {
    if (error is TimeoutException) {
      return 'The server took too long to respond. Check your connection and try again.';
    }
    if (error is http.ClientException) {
      return 'Could not connect to the server. Check your connection and try again.';
    }
    if (error is FormatException || error is TypeError) {
      return 'The server returned an unexpected response. Please try again.';
    }
    final message = error.toString();
    if (message.startsWith('Exception: ')) {
      return message.substring('Exception: '.length);
    }
    return 'Something went wrong. Please try again.';
  }

  Future<void> _login() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final token = await _api.login(
        _email.text.trim(),
        _password.text,
      );

      if (!mounted) return;

      setState(() {
        _token = token;
        _password.clear();
      });

      await _loadProfiles(token);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = _friendlyError(error));
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _loadProfiles(String token) async {
    try {
      final profiles = await _api.getProfiles(token);

      if (!mounted) return;
      setState(() {
        _profiles = profiles;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = _friendlyError(error));
    }
  }

  Future<void> _logout() async {
    final token = _token;
    if (token == null) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await _api.logout(token);

      if (!mounted) return;
      setState(() {
        _token = null;
        _profiles = [];
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = _friendlyError(error));
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loggedIn = _token != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(loggedIn ? 'Your apps' : 'Central login'),
        actions: [
          if (loggedIn)
            TextButton(
              onPressed: _loading ? null : _logout,
              child: const Text('Logout'),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: loggedIn ? _buildProfiles() : _buildLogin(),
      ),
    );
  }

  Widget _buildLogin() {
    return ListView(
      children: [
        Text(
          'Sign in to your hub',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Email',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _password,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Password',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        if (_error != null) ...[
          Text(_error!, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 16),
        ],
        FilledButton(
          onPressed: _loading ? null : _login,
          child: Text(_loading ? 'Signing in...' : 'Sign in'),
        ),
      ],
    );
  }

  Widget _buildProfiles() {
    return ListView(
      children: [
        const Text('Choose an application'),
        const SizedBox(height: 16),
        if (_error != null) ...[
          Text(_error!, style: const TextStyle(color: Colors.red)),
          TextButton(
            onPressed: () => _loadProfiles(_token!),
            child: const Text('Retry loading profiles'),
          ),
        ],
        for (final profile in _profiles)
          Card(
            child: ListTile(
              title: Text(_serviceName(profile['service'] as String)),
              subtitle: Text(
                profile['linked'] == true ? 'Linked' : 'Not linked',
              ),
              leading: const Icon(Icons.apps),
              onTap: () {
                final Widget? app = switch (profile['service']) {
                  'crop' => const CropModule(),
                  'sms' => const StudentModule(),
                  'expense' => const ExpenseModule(),
                  _ => null,
                };
                if (app != null) {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => app),
                  );
                }
              },
            ),
          ),
      ],
    );
  }

  String _serviceName(String service) {
    switch (service) {
      case 'sms':
        return 'Student Management';
      case 'crop':
        return 'Crop Disease Detector';
      case 'expense':
        return 'Expense Tracker';
      default:
        return service;
    }
  }
}
