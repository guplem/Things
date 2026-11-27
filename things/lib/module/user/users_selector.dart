import "dart:async";
import "package:flutter/material.dart";
import "package:things/global/widgets/data_widget.dart";
import "package:things/theme/app_icons.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/module/user/data/user_fs.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/flutter_essentials/library.dart";

class UsersSelector extends DataWidget<Set<UserFS>, Set<UserFS>> {
  final Set<String> usersThatCannotBeInteractedWith;

  const UsersSelector({super.key, required super.initialValue, required this.usersThatCannotBeInteractedWith, required super.onUpdate});

  @override
  State<UsersSelector> createState() => _UsersSelectorState();
}

class _UsersSelectorState extends State<UsersSelector> {
  final TextEditingController searchTextController = TextEditingController();
  late Set<UserFS> selected;
  Set<UserFS> filteredOptions = {};
  String searchQuery = "";
  Timer? _debounce;
  final ValueNotifier<bool> _isFiltering = ValueNotifier<bool>(false);
  // The picker shows only the users who put the email of the logged user in their allow-list (see UserDirectory).
  late final Future<_Candidates> _candidates = _loadCandidates();

  @override
  void initState() {
    super.initState();
    selected = widget.initialValue;
    // Initialize filteredOptions right away similar to ThingsSelector
    _updateFilteredOptions();
  }

  @override
  void didUpdateWidget(UsersSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.usersThatCannotBeInteractedWith != widget.usersThatCannotBeInteractedWith) {
      _updateFilteredOptions();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    searchTextController.dispose();
    _isFiltering.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    // Debounce the search query to avoid making too many searches
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 200), () {
      if (searchQuery != query) {
        searchQuery = query;
        _updateFilteredOptions();
      }
    });
  }

  void _updateFilteredOptions() {
    // Simplify by removing special empty query handling - use the same approach as ThingsSelector
    _isFiltering.value = true;

    // Schedule filtering work off the UI thread
    Future.microtask(() async {
      final _Candidates candidates = await _candidates;
      final String query = searchQuery.trim().toLowerCase();
      final Set<UserFS> searchResults = candidates.users
          .where((UserFS user) => query.isEmpty || (user.displayName ?? "").toLowerCase().contains(query))
          .toSet();

      // Exclude already selected users (by ID: the selected copy can hold other fields)
      searchResults.removeWhere((element) => selected.any((UserFS user) => user.id == element.id));
      // Exclude users to exclude
      final filteredSearchResults = searchResults.where((element) => !widget.usersThatCannotBeInteractedWith.contains(element.id)).toSet();

      if (mounted) {
        setState(() {
          filteredOptions = filteredSearchResults;
          _isFiltering.value = false;
        });
      }
    });
  }

  Future<_Candidates> _loadCandidates() async {
    try {
      if (!await UserRepository().loggedUserEmailIsVerified()) return const _Candidates(emailVerified: false, users: <UserFS>{});
      return _Candidates(emailVerified: true, users: await UserRepository().usersWhoAllowLoggedUser());
    } catch (error) {
      Debug.logError("Failed to load the users who allow the logged user: $error");
      // A failure must not read as "nobody allows you": that sends the person to ask for an entry that may already exist.
      return const _Candidates(emailVerified: true, users: <UserFS>{}, failed: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: kThemeAnimationDuration,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ValueListenableBuilder<bool>(
            valueListenable: _isFiltering,
            builder: (context, isFiltering, child) {
              return TextField(
                controller: searchTextController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
                  prefixIcon: const Icon(AppIcons.search),
                  suffixIcon: Padding(
                    padding: const EdgeInsets.all(10),
                    child: SizedBox.square(dimension: 10, child: isFiltering ? const CircularProgressIndicator() : null),
                  ),
                  hintText: localizedText(context).selectAMasc(localizedText(context).user(1)),
                ),
                onChanged: _onSearchChanged,
                onEditingComplete: () => FocusManager.instance.primaryFocus?.unfocus(),
              );
            },
          ),
          const Gap.verticalNewSection(),
          Builder(
            builder: (context) {
              // Use ThingsSelector's approach - create a combined list and then map it
              final List<UserData> combinedList = [
                ...selected.map((user) => UserData(user: user, isInSelected: true)),
                ...filteredOptions.map((user) => UserData(user: user, isInSelected: false)),
              ];

              final List<Widget> listItems = combinedList
                  .map(
                    (userData) => UserCheckboxListTileItem(
                      user: userData.user,
                      isSelected: userData.isInSelected,
                      onSelectionChanged: (isSelected) {
                        setState(() {
                          if (isSelected && !userData.isInSelected) {
                            selected.add(userData.user);
                            widget.onUpdate(selected);
                            // Remove from filtered options to prevent duplication
                            filteredOptions.remove(userData.user);
                          } else if (!isSelected && userData.isInSelected) {
                            selected.remove(userData.user);
                            widget.onUpdate(selected);
                            // Refresh filtered options, maybe the search matches the unselected
                            _updateFilteredOptions();
                          }
                        });
                      },
                      isEnabled: !widget.usersThatCannotBeInteractedWith.contains(userData.user.id),
                    ),
                  )
                  .toList();

              return Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      ...listItems,
                      // Simplify the no results check like in ThingsSelector
                      if (filteredOptions.isEmpty && !_isFiltering.value)
                        FutureBuilder<_Candidates>(
                          future: _candidates,
                          builder: (BuildContext context, AsyncSnapshot<_Candidates> snapshot) {
                            final _Candidates? candidates = snapshot.data;
                            if (candidates == null) return const SizedBox.shrink();
                            if (candidates.failed) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 16.0),
                                child: Text(localizedText(context).couldNotLoadPeopleWhoAllowYou, textAlign: TextAlign.center),
                              );
                            }
                            if (!candidates.emailVerified) return const _VerifyEmailNotice();
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 16.0),
                              child: Text(
                                candidates.users.isEmpty ? localizedText(context).nobodyAllowsYouYet : localizedText(context).noResultsFound,
                                textAlign: TextAlign.center,
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Candidates {
  final bool emailVerified;
  final Set<UserFS> users;
  final bool failed;

  const _Candidates({required this.emailVerified, required this.users, this.failed = false});
}

class _VerifyEmailNotice extends StatelessWidget {
  const _VerifyEmailNotice();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Column(
        children: [
          Text(localizedText(context).verifyEmailToAddMembers, textAlign: TextAlign.center),
          const Gap.vertical(),
          FilledButton.tonal(
            onPressed: () async {
              bool sent = true;
              try {
                await UserRepository().sendEmailVerification();
              } catch (error) {
                // For example "too-many-requests" when the person taps again too soon.
                Debug.logError("Failed to send the verification email: $error");
                sent = false;
              }
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(sent ? localizedText(context).verificationEmailSent : localizedText(context).couldNotSendVerificationEmail),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: Text(localizedText(context).sendVerificationEmail),
          ),
        ],
      ),
    );
  }
}

// Helper class to handle combined list items
class UserData {
  final UserFS user;
  final bool isInSelected;

  UserData({required this.user, required this.isInSelected});
}

// Extract checkbox item to avoid rebuilding the entire list when just one selection changes
class UserCheckboxListTileItem extends StatelessWidget {
  final UserFS user;
  final bool isSelected;
  final bool isEnabled;
  final ValueChanged<bool> onSelectionChanged;

  const UserCheckboxListTileItem({super.key, required this.user, required this.isSelected, required this.onSelectionChanged, this.isEnabled = true});

  @override
  Widget build(BuildContext context) {
    try {
      return CheckboxListTile(
        value: isSelected,
        selected: isSelected,
        title: Text(user.displayName ?? localizedText(context).noSomethingExist(localizedText(context).name)),
        enabled: isEnabled,
        onChanged: (state) => onSelectionChanged(state ?? false),
      );
    } catch (e) {
      // User might have been removed or not found
      return const SizedBox.shrink();
    }
  }
}
