<p align="center"><img src="Resources/icon.png" width="128" alt="Chojema OptHan"></p>

# Chojema OptHan

[English](README.en.md)

맥의 오른쪽 Option 키를 한/영 전환 키로 바꿔 주는 메뉴 막대 앱입니다.

| 입력 | 동작 |
|---|---|
| 오른쪽 Option 눌렀다 떼기 | 한/영 전환 |
| 오른쪽 Option + H | 한자 변환 |

왼쪽 Option 키는 그대로 동작합니다. 특수 문자는 왼쪽 Option으로 입력하세요.

## 요구 사항

- macOS 13 이상(Apple silicon, Intel)
- 입력 소스에 영문(ABC 등)과 한국어(2벌식 등) 등록

## 설치

1. [Releases](../../releases/latest)에서 `ChojemaOptHan-버전.zip`을 내려받아 압축을 풀고, `Chojema OptHan.app`을 “응용 프로그램” 폴더로 옮깁니다.
2. 앱을 엽니다. 확인되지 않은 개발자 경고가 나오면 “시스템 설정 > 개인정보 보호 및 보안”에서 “그래도 열기”를 누릅니다.
3. “시스템 설정 > 개인정보 보호 및 보안 > 손쉬운 사용”에서 Chojema OptHan을 켭니다. 켜는 즉시 동작합니다.
4. 메뉴 막대의 ⌥ 아이콘에서 “로그인 시 자동 실행”을 켜 둘 수 있습니다.

## 업데이트

새 버전으로 바꾼 뒤 동작하지 않으면 “손쉬운 사용” 목록에서 Chojema OptHan을 빼고(−) 다시 켭니다.

## 참고

- 한/영 전환은 “시스템 설정 > 키보드 > 키보드 단축키 > 입력 소스”의 “이전 입력 소스 선택” 단축키를 사용합니다. 이 단축키를 꺼 두면 한국어와 영문 입력 소스를 직접 전환합니다.
- 한자 변환은 한국어 입력 상태에서 동작합니다.
- 오른쪽 Option과 H 이외의 키를 함께 누르면 일반 Option 조합으로 동작합니다.
- 비밀번호 입력란처럼 보안 입력이 켜진 곳에서는 동작하지 않습니다.

## 제거

메뉴에서 “Chojema OptHan 종료”를 누르고 앱을 휴지통으로 옮깁니다.

## 소스에서 빌드

```sh
./build.sh
```

## 라이선스

[MIT](LICENSE)
