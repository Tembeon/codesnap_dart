import 'package:codesnap_dart/codesnap_dart.dart';
import 'package:test/test.dart';

void main() {
  test('exception formatting includes code and message', () {
    const errorCode = 5;
    const message = 'example error';
    final exception = CodesnapNativeException(errorCode, message);

    expect(exception.toString(), contains('$errorCode'));
    expect(exception.toString(), contains(message));
  });
}
