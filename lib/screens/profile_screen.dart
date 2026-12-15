import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../presenters/auth_presenter.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.user});

  final User user;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _presenter = AuthPresenter();
  final _name = TextEditingController();

  bool _editing = false;
  bool _busy = false;

  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit({bool logout = false}) async {
    if (_busy) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _busy = true;
      _error = null;
    });

    final error = logout
        ? await _presenter.logout()
        : await _presenter.saveName(widget.user.uid, _name.text);

    if (!mounted) return;

    setState(() {
      _busy = false;
      _error = error;

      if (!logout && error == null) {
        _editing = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.user.displayName?.trim() ?? '';
    final needsName = name.isEmpty;
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Center(
          child: CircleAvatar(
            radius: 40,
            backgroundColor: Color(0xFFEDE9FE),
            child: Icon(
              Icons.person_outline,
              size: 44,
              color: Color(0xFF312E81),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          needsName ? 'What should we call you?' : name,
          style: theme.textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          widget.user.email ?? 'No email available',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        if (needsName || _editing) ...[
          TextField(
            controller: _name,
            enabled: !_busy,
            textCapitalization: TextCapitalization.words,
            onSubmitted: (_) => _submit(),
            decoration: const InputDecoration(
              labelText: 'Display name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _busy ? null : () => _submit(),
            child: Text(needsName ? 'Finish setup' : 'Save changes'),
          ),
          if (!needsName)
            TextButton(
              onPressed: _busy
                  ? null
                  : () => setState(() {
                      _editing = false;
                      _error = null;
                    }),
              child: const Text('Cancel'),
            ),
        ] else
          FilledButton.icon(
            onPressed: _busy
                ? null
                : () => setState(() {
                    _name.text = name;
                    _editing = true;
                    _error = null;
                  }),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit profile'),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _busy ? null : () => _submit(logout: true),
          icon: const Icon(Icons.logout),
          label: const Text('Sign out'),
        ),
        SizedBox(height: 16),
        Text('Credit to Emre Öksüz and Shreyash Gade'),
        Text('for the datasets used in this project'),
        SizedBox(height: 16),
        Text('And credit to AbdiCobos for card images'),
        Text('and model inspiration for blackjack.'),
        if (_busy) const LinearProgressIndicator(),
        if (_error != null)
          Text(
            _error!,
            style: TextStyle(color: theme.colorScheme.error),
            textAlign: TextAlign.center,
          ),
      ],
    );
  }
}
