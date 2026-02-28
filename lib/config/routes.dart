import 'package:flutter/material.dart';
import '../screens/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/main_shell.dart';
import '../screens/meeting/meeting_entry_screen.dart';
import '../screens/meeting/waiting_room_screen.dart';
import '../screens/meeting/meeting_room_screen.dart';
import '../screens/messenger/chat_screen.dart';
import '../screens/messenger/new_conversation_screen.dart';
import '../screens/calls/call_screen.dart';
import '../screens/calls/incoming_call_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String main = '/main';
  static const String meetingEntry = '/meeting/entry';
  static const String waitingRoom = '/meeting/waiting';
  static const String meetingRoom = '/meeting/room';
  static const String chat = '/messenger/chat';
  static const String newConversation = '/messenger/new';
  static const String call = '/call';
  static const String incomingCall = '/call/incoming';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case main:
        return MaterialPageRoute(builder: (_) => const MainShell());
      case meetingEntry:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => MeetingEntryScreen(meetingCode: args?['meetingCode']),
        );
      case waitingRoom:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => WaitingRoomScreen(meetingCode: args['meetingCode']),
        );
      case meetingRoom:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => MeetingRoomScreen(meetingCode: args['meetingCode']),
        );
      case chat:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => ChatScreen(
            conversationId: args['conversationId'],
            title: args['title'] ?? 'Chat',
          ),
        );
      case newConversation:
        return MaterialPageRoute(builder: (_) => const NewConversationScreen());
      case call:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => CallScreen(callId: args['callId']),
        );
      case incomingCall:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => IncomingCallScreen(callData: args['callData']),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
