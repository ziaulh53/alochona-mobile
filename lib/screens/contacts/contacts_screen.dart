import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/contact_provider.dart';
import '../../widgets/empty_state.dart';
import 'widgets/contact_tile.dart';
import 'widgets/contact_request_tile.dart';
import 'widgets/search_users_sheet.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ContactProvider>();
      provider.loadContacts();
      provider.loadRequests();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showSearchSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<ContactProvider>(),
        child: const SearchUsersSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contacts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add),
            onPressed: _showSearchSheet,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Contacts'),
            Tab(text: 'Requests'),
          ],
        ),
      ),
      body: Consumer<ContactProvider>(
        builder: (context, provider, _) {
          return TabBarView(
            controller: _tabController,
            children: [
              // Contacts tab
              provider.isLoading && provider.contacts.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : provider.contacts.isEmpty
                      ? const EmptyState(
                          icon: Icons.people_outlined,
                          title: 'No contacts yet',
                          subtitle: 'Search and add people',
                        )
                      : RefreshIndicator(
                          onRefresh: () => provider.loadContacts(),
                          child: ListView.separated(
                            itemCount: provider.contacts.length,
                            separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
                            itemBuilder: (context, index) {
                              final contact = provider.contacts[index];
                              final otherUser = contact.addressee;
                              if (otherUser == null) return const SizedBox.shrink();

                              return ContactTile(
                                user: otherUser,
                                onRemove: () => provider.removeContact(contact.id),
                              );
                            },
                          ),
                        ),
              // Requests tab
              provider.requests.isEmpty
                  ? const EmptyState(
                      icon: Icons.mail_outlined,
                      title: 'No pending requests',
                    )
                  : RefreshIndicator(
                      onRefresh: () => provider.loadRequests(),
                      child: ListView.separated(
                        itemCount: provider.requests.length,
                        separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
                        itemBuilder: (context, index) {
                          final request = provider.requests[index];
                          return ContactRequestTile(
                            request: request,
                            onAccept: () => provider.acceptRequest(request.id),
                            onDecline: () => provider.removeContact(request.id),
                          );
                        },
                      ),
                    ),
            ],
          );
        },
      ),
    );
  }
}
