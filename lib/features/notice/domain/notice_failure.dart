/// Failures the notice feature can surface. The UI maps every case to a
/// friendly message, so no raw error text ever reaches the user.
sealed class NoticeFailure implements Exception {
  const NoticeFailure();
}

/// No connection, or the request timed out.
final class NoticeNetworkFailure extends NoticeFailure {
  const NoticeNetworkFailure();
}

/// The server answered with an error.
final class NoticeServerFailure extends NoticeFailure {
  const NoticeServerFailure();
}
