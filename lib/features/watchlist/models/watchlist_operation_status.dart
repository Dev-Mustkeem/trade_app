/// Typed outcome returned by watchlist collection mutations.
enum WatchlistOperationStatus {
  /// The requested mutation was durably persisted.
  success,

  /// The supplied name was empty or exceeded 24 characters.
  invalidName,

  /// Another watchlist already uses the supplied name.
  duplicateName,

  /// The requested watchlist identifier no longer exists.
  notFound,

  /// Another watchlist mutation is currently being persisted.
  busy,

  /// Local persistence rejected the mutation and state was rolled back.
  persistenceFailure,
}
