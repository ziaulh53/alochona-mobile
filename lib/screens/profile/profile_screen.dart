import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../config/app_config.dart';
import '../../config/routes.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/avatar_widget.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late String _userId;
  bool _isEmailPublic = false;
  bool _isEditingUserId = false;
  final _userIdController = TextEditingController();
  String? _userIdError;
  bool _isCheckingAvailability = false;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    _userId = _generateUserId(auth.user?.name, auth.user?.email);
    _userIdController.text = _userId;
  }

  @override
  void dispose() {
    _userIdController.dispose();
    super.dispose();
  }

  String _generateUserId(String? name, String? email) {
    // Auto-generate from name and email prefix
    final namePart = (name ?? 'user')
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]'), '');
    final emailPart = (email ?? '')
        .split('@')
        .first
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]'), '');
    return '${namePart.isNotEmpty ? namePart : emailPart}_$emailPart';
  }

  String get _profileUrl => '${AppConfig.baseUrl}/profile/$_userId';

  void _copyProfileUrl() {
    Clipboard.setData(ClipboardData(text: _profileUrl));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile URL copied to clipboard!')),
    );
  }

  void _shareProfile() {
    // Using clipboard as a simple share mechanism
    // In production, use share_plus package
    Clipboard.setData(ClipboardData(text: _profileUrl));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile URL copied! Share it with your friends.')),
    );
  }

  Future<void> _checkAvailability(String userId) async {
    if (userId.length < 3) {
      setState(() => _userIdError = 'User ID must be at least 3 characters');
      return;
    }

    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(userId)) {
      setState(() => _userIdError = 'Only letters, numbers, and underscores allowed');
      return;
    }

    setState(() {
      _isCheckingAvailability = true;
      _userIdError = null;
    });

    // Simulate availability check
    // In production, call: api.get('/users/check-username?username=$userId')
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    setState(() {
      _isCheckingAvailability = false;
      // For now, always available (backend would need a new endpoint)
      _userId = userId;
      _isEditingUserId = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('User ID updated!')),
    );
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        final user = auth.user;
        if (user == null) return const SizedBox.shrink();

        return Scaffold(
          appBar: AppBar(title: const Text('Profile')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Avatar and name
                AvatarWidget(
                  name: user.name,
                  imageUrl: user.picture,
                  radius: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  user.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  '@$_userId',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),

                const SizedBox(height: 24),

                // User ID section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.alternate_email, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'User ID',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _isEditingUserId = !_isEditingUserId;
                                  if (_isEditingUserId) {
                                    _userIdController.text = _userId;
                                  }
                                });
                              },
                              child: Text(_isEditingUserId ? 'Cancel' : 'Edit'),
                            ),
                          ],
                        ),
                        if (_isEditingUserId) ...[
                          const SizedBox(height: 8),
                          TextField(
                            controller: _userIdController,
                            decoration: InputDecoration(
                              hintText: 'Enter new user ID',
                              errorText: _userIdError,
                              suffixIcon: _isCheckingAvailability
                                  ? const Padding(
                                      padding: EdgeInsets.all(12),
                                      child: SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      ),
                                    )
                                  : IconButton(
                                      icon: const Icon(Icons.check),
                                      onPressed: () => _checkAvailability(
                                        _userIdController.text.trim(),
                                      ),
                                    ),
                            ),
                          ),
                        ] else
                          Text(
                            '@$_userId',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Email section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.email_outlined, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Email',
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _isEmailPublic ? (user.email ?? '') : _maskEmail(user.email ?? ''),
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _isEmailPublic,
                          onChanged: (value) {
                            setState(() => _isEmailPublic = value);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8, top: 4),
                  child: Text(
                    _isEmailPublic ? 'Email is visible to others' : 'Email is hidden from others',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                  ),
                ),

                const SizedBox(height: 24),

                // Profile URL section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.link, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Profile URL',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _profileUrl,
                                  style: Theme.of(context).textTheme.bodySmall,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.copy, size: 18),
                                onPressed: _copyProfileUrl,
                                tooltip: 'Copy URL',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _shareProfile,
                            icon: const Icon(Icons.share),
                            label: const Text('Share Profile'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Member since
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: const Text('Member Since'),
                    subtitle: Text(
                      user.createdAt != null
                          ? '${user.createdAt!.day}/${user.createdAt!.month}/${user.createdAt!.year}'
                          : 'Unknown',
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Logout button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _handleLogout,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                      side: BorderSide(color: Theme.of(context).colorScheme.error),
                    ),
                    icon: const Icon(Icons.logout),
                    label: const Text('Logout'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _maskEmail(String email) {
    final parts = email.split('@');
    if (parts.length != 2) return '****';
    final name = parts[0];
    final domain = parts[1];
    if (name.length <= 2) return '**@$domain';
    return '${name[0]}${'*' * (name.length - 2)}${name[name.length - 1]}@$domain';
  }
}
