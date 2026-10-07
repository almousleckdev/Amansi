class ItemSubmission {
  const ItemSubmission.added() : closes = true, message = null;

  const ItemSubmission.cancelled() : closes = false, message = null;

  const ItemSubmission.failed(String this.message) : closes = false;

  final bool closes;
  final String? message;
}
