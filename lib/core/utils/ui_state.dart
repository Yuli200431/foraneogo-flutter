sealed class UiState<T> {
  const UiState();
}

final class Initial<T> extends UiState<T> {
  const Initial();
}

final class Loading<T> extends UiState<T> {
  const Loading();
}

final class Data<T> extends UiState<T> {
  final T data;

  const Data(this.data);
}

final class Empty<T> extends UiState<T> {
  const Empty();
}

final class Failure<T> extends UiState<T> {
  final String message;

  const Failure(this.message);
}
