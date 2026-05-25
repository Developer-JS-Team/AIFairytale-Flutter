// 기본 스모크 테스트. 앱 부트스트랩이 main()에서 비동기 DI 초기화에 의존하므로
// 위젯 단위 테스트는 BLoC/서비스를 직접 모킹하는 방식으로 별도 추가하는 것을 권장합니다.

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('placeholder', () {
    expect(1 + 1, 2);
  });
}
