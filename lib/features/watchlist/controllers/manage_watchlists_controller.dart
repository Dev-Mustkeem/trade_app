import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trade_app/features/watchlist/controllers/watchlist_controller.dart';
import 'package:trade_app/features/watchlist/models/watchlist.dart';
import 'package:trade_app/features/watchlist/models/watchlist_operation_status.dart';

/// Coordinates Manage Watchlists form state and persisted CRUD operations.
class ManageWatchlistsController extends GetxController {
  /// Creates the route-scoped controller using the active [watchlists].
  ManageWatchlistsController(this._watchlists);

  final WatchlistController _watchlists;
  final RxnString _editingId = RxnString();
  final RxnString _errorMessage = RxnString();

  /// Text input used to create a watchlist.
  final TextEditingController createNameController = TextEditingController();

  /// Text input displayed while renaming a watchlist.
  final TextEditingController renameController = TextEditingController();

  /// Focus owner for the active inline rename input.
  final FocusNode renameFocusNode = FocusNode();

  /// Current watchlists in their persisted display order.
  UnmodifiableListView<Watchlist> get watchlists => _watchlists.watchlists;

  /// Identifier of the row currently in inline rename mode.
  String? get editingId => _editingId.value;

  /// Current validation or persistence error shown below the create form.
  String? get errorMessage => _errorMessage.value;

  /// Whether the row identified by [id] is being renamed.
  bool isEditing(String id) => _editingId.value == id;

  /// Creates a watchlist from the trimmed create input.
  ///
  /// Returns after persistence completes. Clears the input on success and
  /// exposes a user-facing validation message on failure.
  Future<void> createWatchlist() async {
    final WatchlistOperationStatus status = await _watchlists.createWatchlist(
      createNameController.text,
    );
    _errorMessage.value = _messageFor(status);
    if (status == WatchlistOperationStatus.success) {
      createNameController.clear();
    }
  }

  /// Starts inline rename mode for [watchlist].
  ///
  /// Returns after the current name is selected and the input receives focus.
  void beginRename(Watchlist watchlist) {
    _errorMessage.value = null;
    _editingId.value = watchlist.id;
    renameController.text = watchlist.name;
    renameController.selection = TextSelection(
      baseOffset: 0,
      extentOffset: renameController.text.length,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!isClosed) {
        renameFocusNode.requestFocus();
      }
    });
  }

  /// Persists the active inline rename.
  ///
  /// Returns after persistence completes. Rename mode closes only on success.
  Future<void> confirmRename() async {
    final String? id = _editingId.value;
    if (id == null) {
      return;
    }
    final WatchlistOperationStatus status = await _watchlists.renameWatchlist(
      id,
      renameController.text,
    );
    _errorMessage.value = _messageFor(status);
    if (status == WatchlistOperationStatus.success) {
      cancelRename();
    }
  }

  /// Cancels inline rename without changing persistence.
  void cancelRename() {
    _editingId.value = null;
    renameController.clear();
    renameFocusNode.unfocus();
  }

  /// Deletes [watchlist] without affecting any other feature data.
  ///
  /// Returns after persistence completes and reports failures through
  /// [errorMessage].
  Future<void> deleteWatchlist(Watchlist watchlist) async {
    final WatchlistOperationStatus status = await _watchlists.deleteWatchlist(
      watchlist.id,
    );
    _errorMessage.value = _messageFor(status);
    if (_editingId.value == watchlist.id) {
      cancelRename();
    }
  }

  /// Releases route-owned text and focus resources.
  @override
  void onClose() {
    createNameController.dispose();
    renameController.dispose();
    renameFocusNode.dispose();
    super.onClose();
  }

  /// Maps [status] to reference copy or a concise persistence error.
  String? _messageFor(WatchlistOperationStatus status) {
    return switch (status) {
      WatchlistOperationStatus.success => null,
      WatchlistOperationStatus.invalidName =>
        'Enter a valid watchlist name of up to 24 characters.',
      WatchlistOperationStatus.duplicateName =>
        'A watchlist with this name already exists.',
      WatchlistOperationStatus.notFound =>
        'This watchlist is no longer available.',
      WatchlistOperationStatus.busy =>
        'Another watchlist change is still being saved.',
      WatchlistOperationStatus.persistenceFailure =>
        'Could not save the watchlist change. Try again.',
    };
  }
}
