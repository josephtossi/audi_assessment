import 'package:example_project/data/repository/user_repository.dart';
import 'package:example_project/services/service_locator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/user_model.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return getItInstance<UserRepository>();
});

class UserListState {
  final List<UserModel> users;
  final bool isLoading;
  final bool isPaginating;
  final int page;
  final String search;

  UserListState({
    this.users = const [],
    this.isLoading = false,
    this.isPaginating = false,
    this.page = 1,
    this.search = '',
  });

  UserListState copyWith({
    List<UserModel>? users,
    bool? isLoading,
    bool? isPaginating,
    int? page,
    String? search,
  }) =>
      UserListState(
        users: users ?? this.users,
        isLoading: isLoading ?? this.isLoading,
        isPaginating: isPaginating ?? this.isPaginating,
        page: page ?? this.page,
        search: search ?? this.search,
      );
}

final userListProvider =
    StateNotifierProvider<UserListNotifier, UserListState>((ref) {
  return UserListNotifier(ref.read(userRepositoryProvider));
});

class UserListNotifier extends StateNotifier<UserListState> {
  final UserRepository repo;

  UserListNotifier(this.repo) : super(UserListState()) {
    loadUsers();
  }

  Future<void> loadUsers() async {
    state = state.copyWith(isLoading: true);

    final users = await repo.getUsers(1);

    state = state.copyWith(users: users, isLoading: false, page: 1);
  }

  /// client-side search ( can be backend sided as well)
  void search(String query) {
    state = state.copyWith(search: query);
  }

  Future<void> loadMore() async {
    if (state.isPaginating) return;

    state = state.copyWith(isPaginating: true);

    final nextPage = state.page + 1;
    final moreUsers = await repo.getUsers(nextPage);

    state = state.copyWith(
      users: [...state.users, ...moreUsers],
      isPaginating: false,
      page: nextPage,
    );
  }

  List<UserModel> get filteredUsers {
    if (state.search.isEmpty) return state.users;
    return state.users
        .where((u) =>
            u.firstName.toLowerCase().contains(state.search.toLowerCase()))
        .toList();
  }
}
