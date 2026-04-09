import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/member_repository.dart';
import '../data/user_model.dart';

final memberRepositoryProvider = Provider<MemberRepository>((ref) {
  return FirebaseMemberRepository();
});

/// Paginated member list state
class MembersState {
  final List<UserModel> members;
  final bool isLoading;
  final bool hasMore;
  final String? error;

  const MembersState({
    this.members = const [],
    this.isLoading = false,
    this.hasMore = true,
    this.error,
  });

  MembersState copyWith({
    List<UserModel>? members,
    bool? isLoading,
    bool? hasMore,
    String? error,
  }) =>
      MembersState(
        members: members ?? this.members,
        isLoading: isLoading ?? this.isLoading,
        hasMore: hasMore ?? this.hasMore,
        error: error,
      );
}

class MembersNotifier extends StateNotifier<MembersState> {
  MembersNotifier(this._repo) : super(const MembersState()) {
    load();
  }

  final MemberRepository _repo;

  Future<void> load() async {
    if (state.isLoading || !state.hasMore) return;
    state = state.copyWith(isLoading: true);

    try {
      final results = await _repo.getMembers();
      state = state.copyWith(
        members: [...state.members, ...results],
        isLoading: false,
        hasMore: results.length == 20,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> refresh() async {
    state = const MembersState();
    await load();
  }
}

final membersNotifierProvider =
    StateNotifierProvider<MembersNotifier, MembersState>((ref) {
  return MembersNotifier(ref.read(memberRepositoryProvider));
});

final activeMemberCountProvider = FutureProvider<int>((ref) {
  return ref.read(memberRepositoryProvider).getActiveMemberCount();
});
