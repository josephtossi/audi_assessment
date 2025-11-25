import 'package:example_project/providers/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'user_detail_screen.dart';

class UserListScreen extends ConsumerWidget {
  const UserListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userState = ref.watch(userListProvider);
    final notifier = ref.read(userListProvider.notifier);
    /// filtered users
    final users = notifier.filteredUsers;

    return Scaffold(
      appBar: AppBar(
        title: Text("Users"),
      ),
      body: RefreshIndicator(
        onRefresh: () => notifier.loadUsers(),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                onChanged: notifier.search,
                decoration: InputDecoration(
                  hintText: "Search users",
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),

            Expanded(
              child: NotificationListener<ScrollNotification>(
                onNotification: (scroll) {
                  /// reached the end of the list
                  if (scroll.metrics.pixels
                      == scroll.metrics.maxScrollExtent) {
                    /// call the load more ( add new users if they exist )
                    notifier.loadMore();
                  }
                  return false;
                },
                child: ListView.builder(
                  itemCount: users.length + (userState.isPaginating ? 1 : 0),
                  itemBuilder: (_, i) {
                    if (i == users.length) {
                      return Center(child: Padding(
                        padding: EdgeInsets.all(20),
                        child: SizedBox(
                            width: 50,
                            height: 50,
                            child: CircularProgressIndicator(color: Colors.yellow,)),
                      ));
                    }

                    final user = users[i];

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: NetworkImage(user.avatar),
                      ),
                      title: Text("${user.firstName} ${user.lastName}"),
                      subtitle: Text(user.email),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => UserDetailScreen(user: user),
                        ),
                      ),
                    );
                  },
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}