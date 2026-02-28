import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/socket_provider.dart';
import '../providers/messenger_provider.dart';
import '../providers/call_provider.dart';
import '../config/routes.dart';
import 'dashboard/dashboard_screen.dart';
import 'messenger/conversations_screen.dart';
import 'contacts/contacts_screen.dart';
import 'calls/calls_screen.dart';
import 'profile/profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with WidgetsBindingObserver {
  int _currentIndex = 0;

  final _screens = const [
    DashboardScreen(),
    ConversationsScreen(),
    ContactsScreen(),
    CallsScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeSocket();
  }

  Future<void> _initializeSocket() async {
    final auth = context.read<AuthProvider>();
    if (!auth.isAuthenticated) return;

    final socket = context.read<SocketProvider>();
    await socket.connect();

    if (!mounted) return;

    // Setup messenger socket listeners
    final messenger = context.read<MessengerProvider>();
    messenger.setupSocketListeners(auth.user!.id);

    // Setup call socket listeners
    final call = context.read<CallProvider>();
    call.setupSocketListeners();

    // Listen for incoming calls
    call.addListener(_handleIncomingCall);

    // Listen for forced logout
    auth.addListener(_handleAuthChange);
  }

  void _handleIncomingCall() {
    final call = context.read<CallProvider>();
    if (call.incomingCall != null) {
      Navigator.of(context).pushNamed(
        AppRoutes.incomingCall,
        arguments: {'callData': call.incomingCall!.toJson()},
      );
    }
  }

  void _handleAuthChange() {
    final auth = context.read<AuthProvider>();
    if (!auth.isAuthenticated && mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final socket = context.read<SocketProvider>();

    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        socket.disconnect();
        break;
      case AppLifecycleState.resumed:
        _initializeSocket();
        break;
      default:
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final auth = context.read<AuthProvider>();
    auth.removeListener(_handleAuthChange);
    context.read<CallProvider>().removeListener(_handleIncomingCall);
    context.read<MessengerProvider>().removeSocketListeners();
    context.read<CallProvider>().removeSocketListeners();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_outlined),
            selectedIcon: Icon(Icons.chat),
            label: 'Messages',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outlined),
            selectedIcon: Icon(Icons.people),
            label: 'Contacts',
          ),
          NavigationDestination(
            icon: Icon(Icons.call_outlined),
            selectedIcon: Icon(Icons.call),
            label: 'Calls',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outlined),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
