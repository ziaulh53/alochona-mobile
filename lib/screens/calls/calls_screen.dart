import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/call_provider.dart';
import '../../widgets/empty_state.dart';
import 'widgets/call_tile.dart';

class CallsScreen extends StatefulWidget {
  const CallsScreen({super.key});

  @override
  State<CallsScreen> createState() => _CallsScreenState();
}

class _CallsScreenState extends State<CallsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CallProvider>().loadCalls();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Calls')),
      body: Consumer<CallProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.calls.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.calls.isEmpty) {
            return const EmptyState(
              icon: Icons.call_outlined,
              title: 'No calls yet',
              subtitle: 'Call a contact to get started',
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadCalls(),
            child: ListView.separated(
              itemCount: provider.calls.length,
              separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
              itemBuilder: (context, index) {
                final call = provider.calls[index];
                return CallTile(
                  call: call,
                  currentUserId: auth.user?.id ?? '',
                );
              },
            ),
          );
        },
      ),
    );
  }
}
