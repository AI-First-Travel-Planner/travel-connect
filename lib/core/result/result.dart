import 'failure.dart';

/// Kết quả của repository và ApiClient: lỗi đi theo giá trị, không throw qua lớp (rule 04).
sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);

  final Failure failure;
}
