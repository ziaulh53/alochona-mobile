import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/contact_provider.dart';
import '../../../widgets/avatar_widget.dart';
import '../../../widgets/error_dialog.dart';

class SearchUsersSheet extends StatefulWidget {
  const SearchUsersSheet({super.key});

  @override
  State<SearchUsersSheet> createState() => _SearchUsersSheetState();
}

class _SearchUsersSheetState extends State<SearchUsersSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ContactProvider>(
      builder: (context, provider, _) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Search by name or email...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (value) => provider.searchUsers(value),
                ),
              ),
              if (provider.isSearching)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                )
              else
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.4,
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: provider.searchResults.length,
                    itemBuilder: (context, index) {
                      final user = provider.searchResults[index];
                      return ListTile(
                        leading: AvatarWidget(
                          name: user.name,
                          imageUrl: user.picture,
                        ),
                        title: Text(user.name),
                        subtitle: Text(user.email ?? ''),
                        trailing: IconButton(
                          icon: const Icon(Icons.person_add),
                          onPressed: () async {
                            final success = await provider.sendRequest(user.id);
                            if (!context.mounted) return;
                            if (success) {
                              showErrorSnackBar(context, 'Request sent!');
                            } else if (provider.error != null) {
                              showErrorSnackBar(context, provider.error!);
                              provider.clearError();
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
