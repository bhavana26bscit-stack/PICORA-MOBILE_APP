/// Typed failure hierarchy used across data and domain boundaries.
sealed class Failure {
  const Failure(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message';
}

final class StorageFailure extends Failure {
  const StorageFailure(super.message, [super.cause]);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message, [super.cause]);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message, [super.cause]);
}

final class MediaPickerFailure extends Failure {
  const MediaPickerFailure(super.message, [super.cause]);
}
