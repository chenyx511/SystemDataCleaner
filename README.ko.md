# 시스템 데이터 클리너

시스템 설정 → 일반 → 저장 공간의 **시스템 데이터**로 잡히기 쉬운 공간을 정리하는 네이티브 macOS SwiftUI 도구입니다.

[English](README.md) · [简体中文](README.zh-Hans.md) · [日本語](README.ja.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md)

## 업데이트 내역

자세한 내용은 [CHANGELOG.ko.md](CHANGELOG.ko.md). 이번 변경: 시뮬레이터 dyld 캐시 스캔, Cursor/VS Code 비대 DB 탐지, 더 안전한 잔여물 매칭, 더 정확한 확보 용량 표시.

## 기능

- 캐시, 패키지 관리자 캐시, AI 모델, 개발자 파일, 컨테이너/VM, Application Support, 샌드박스, 스냅샷, 휴지통 등 스캔
- 위험 표시: 안전 / 주의 / 보기 전용
- 앱 제거(휴지통 이동) 및 잔여 파일 정리
- 제거 후 남은 잔여물 탐지
- 지원 언어: 중국어 간체, 영어, 일본어, 독일어, 프랑스어, 한국어, 스페인어
- **기본값은 시스템 언어**, 앱에서 전환 가능

## 요구 사항

- macOS 14+
- Xcode / Swift 5.9+

## 빌드 및 실행

```bash
./scripts/build_app.sh
open dist/系统数据清除器.app
```

## 전체 디스크 접근 권한

스캔이 부족해 보이면 **시스템 설정 → 개인정보 보호 및 보안 → 전체 디스크 접근 권한**에 이 앱을 추가하세요.

## 안전 안내

- 먼저 ‘안전’ 항목을 선택하세요
- ‘주의’ 항목은 채팅, 모델, VM, 앱 데이터를 지울 수 있습니다
- macOS 시스템 파일은 삭제하지 않습니다
- 시스템 설정의 수치와 정확히 일치하지 않는 것이 보통입니다

## 라이선스

**Personal-Free Commercial-Restricted (PFCR-1.0)** — [LICENSE](LICENSE)

- 개인 비상업적 사용: **무료**
- 상업적 사용 / 상업적 2차 개발: **별도 인가 필요** — [COMMERCIAL.md](COMMERCIAL.md)
