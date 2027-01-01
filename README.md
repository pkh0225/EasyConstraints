# EasyConstraints

Storyboard / 코드로 잡아 둔 Auto Layout 제약을 `@IBOutlet` 없이 읽고·쓰고·초기화할 수 있는 UIView 확장 라이브러리입니다.

[![SwiftPM compatible](https://img.shields.io/badge/SwiftPM-compatible-brightgreen.svg)](https://swift.org/package-manager/)
[![Platform](https://img.shields.io/badge/platform-iOS%2012%2B-lightgrey.svg)](Package.swift)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

## 특징

- **`view.ec`** 로 제약 constant를 get / set (체이닝 지원)
- Storyboard에서 처음 설정된 값을 **Default**로 기억하고 `resetValue`로 복원
- Android `View.GONE` 스타일의 **`gone` / `goneWidth` / `goneHeight`**
- 코드로 제약을 잡는 **`ec.make()`** 플루언트 API
- 우선순위 변경 **`ec.priority()`**, Safe Area / 서브뷰 배치 헬퍼

<table>
  <tr>
    <td align="center"><img src="Images/demo-value.png" width="220" alt="제약 값 / 기본값 화면"><br>제약 값 / 기본값</td>
    <td align="center"><img src="Images/demo-gone.png" width="220" alt="Gone 화면"><br>Gone</td>
    <td align="center"><img src="Images/demo-subview.png" width="220" alt="서브뷰 배치 화면"><br>서브뷰 배치</td>
  </tr>
</table>

예제 앱: [`Example-iOS`](Example-iOS) (`EasyConstraintTest.xcodeproj`)

## 설치

### Swift Package Manager

Xcode → **File → Add Package Dependencies…** 에서 저장소 URL을 추가하거나, `Package.swift`에 다음을 넣습니다.

```swift
dependencies: [
    .package(url: "https://github.com/pkh0225/EasyConstraints.git", from: "1.0.0")
]
```

```swift
import EasyConstraints
```

## 빠른 시작

### 제약 값 읽기 / 쓰기

이미 Storyboard나 코드로 연결된 제약이 있다면 `ec`로 constant만 다루면 됩니다.

```swift
// set
view.ec.leading = 16
view.ec.leading(10).top(10).trailing(10).bottom(10)

// get
let leading = view.ec.leading
let width = view.ec.width

// Storyboard에 처음 설정된 값
let defaultWidth = view.ec.widthDefault

// Default 값으로 되돌리기
view.ec.resetValue(.top, .trailing, .width, .height)
```

지원 속성: `left`, `right`, `leading`, `trailing`, `top`, `bottom`, `width`, `height`, `centerX`, `centerY`  
존재 여부: `isLeading`, `isWidth`, … (`is` + Attribute)

#### 부호 규칙 (`trailing` / `right` / `bottom`)

`make()`로 만든 `trailing`, `right`, `bottom`은 읽을 때와 쓸 때의 부호가 다릅니다. **의도된 동작입니다.**

- **쓰기**: 안쪽 여백을 양수로 넣습니다. 내부에서 부호를 바꿔 constant에 적용합니다.
- **읽기 / Default**: 제약의 constant를 그대로 돌려줍니다.
- **`resetValue`**: Default 값을 쓰기와 같은 규칙으로 적용하므로 **부호가 바뀝니다.**

```swift
child.ec.make().trailing(parent.trailingAnchor, -10)   // 안쪽 여백 10

child.ec.trailing = 20            // constant = -20 (안쪽 여백 20)
child.ec.trailing                 // -20
child.ec.trailingDefault          // -10

child.ec.resetValue(.trailing)    // constant = +10 (바깥쪽으로 10)
child.ec.trailing = 10            // 처음 위치로 되돌리려면 여백을 양수로 지정
```

Storyboard가 만드는 `superview.trailing = view.trailing + 10` 방향의 제약은 부호가 바뀌지 않아 `resetValue`로 처음 위치에 돌아갑니다. `gone`을 해제할 때는 제약 방향과 관계없이 원래 위치로 복원됩니다.

### 코드로 제약 생성 — `ec.make()`

`ec.make()`는 코드에서 Auto Layout 제약을 체이닝으로 생성합니다.  
호출 시 `translatesAutoresizingMaskIntoConstraints = false`가 자동 적용됩니다.

```swift
let box = UIView()
box.backgroundColor = .systemRed

box.added(to: self.view)
    .ec.make()
    .top(view.safeTopAnchor, 20)
    .leading(view.leadingAnchor, 16)
    .width(80)
    .height(80)
```

#### Edge (부모에 붙이기)

```swift
// leading / trailing / top / bottom 한 번에
child.ec.make().edge(parent)
child.ec.make().edge(parent, UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8))
```

#### 위치 앵커

```swift
view.ec.make()
    .leading(other.leadingAnchor, 16)
    .trailing(other.trailingAnchor, -16)  // 안쪽 여백은 음수
    .left(other.leftAnchor)
    .right(other.rightAnchor)
    .top(other.bottomAnchor, 12)          // other 아래에 배치
    .bottom(parent.safeBottomAnchor, -20)
    .centerX(parent.centerXAnchor)
    .centerY(parent.centerYAnchor, -40)
    .firstBaseline(label.firstBaselineAnchor)
    .lastBaseline(label.lastBaselineAnchor)
```

#### 크기

```swift
// 고정 크기
view.ec.make()
    .width(100)
    .height(50)

// 자신의 너비 대비 높이 비율 (height = width × multiplier)
view.ec.make()
    .width(100)
    .heightRatio(1.5)   // 100 × 150 비율 → 150 / 100

// 자신의 높이 대비 너비 비율 (width = height × multiplier)
view.ec.make()
    .height(150)
    .widthRatio(100.0 / 150.0)

// 비율 변경 / 접기 (multiplier는 변경 불가라 제약 교체)
view.ec.heightRatio = 0.8
view.ec.heightRatio = 0   // 높이 0
view.ec.widthRatio = 0    // 너비 0

// 다른 뷰 대비 비율
view.ec.make()
    .widthAnchor(parent.widthAnchor, multiplier: 0.5)
    .heightAnchor(other.heightAnchor)
```

#### Relation (`≥` / `≤`)

기본값은 `.equal`이며, 세 번째 인자로 relation을 줄 수 있습니다.

```swift
view.ec.make()
    .width(44, .greaterThanOrEqual)
    .height(44, .greaterThanOrEqual)
    .leading(parent.leadingAnchor, 16, .greaterThanOrEqual)
    .trailing(parent.trailingAnchor, -16, .lessThanOrEqual)
```

#### 지원 API 요약

| 메서드 | 설명 |
|--------|------|
| `edge(_:_:)` | 대상 뷰에 inset으로 4면 고정 |
| `leading` / `trailing` / `left` / `right` | X축 앵커 |
| `top` / `bottom` | Y축 앵커 |
| `centerX` / `centerY` | 센터 |
| `firstBaseline` / `lastBaseline` | 베이스라인 |
| `width` / `height` | 고정 상수 |
| `heightRatio` | 자신의 너비 대비 높이 비율 (`height = width × m`) |
| `widthRatio` | 자신의 높이 대비 너비 비율 (`width = height × m`) |
| `widthAnchor` / `heightAnchor` | 다른 dimension + multiplier |

### Gone (공간까지 제거)

```swift
view.ec.gone = true          // 전체 (패딩 + 사이즈)
view.ec.goneWidth = true     // 너비만
view.ec.goneHeight = true    // 높이만

view.ec.gone(.widthPadding)  // width + leading + trailing
view.ec.goneRemove()         // 원래 제약 값으로 복원
```

`GoneType`: `.leading`, `.trailing`, `.top`, `.bottom`, `.width`, `.height`, `.size`, `.padding`, `.all` 및 조합 프리셋

### Priority

```swift
view.ec.priority()
    .width(.defaultHigh)
    .height(.defaultLow)
```

### 서브뷰 / Safe Area 헬퍼

```swift
// 서브뷰를 edgeInsets로 꽉 채우기
parent.addSubViewAutoLayout(child, edgeInsets: .init(top: 10, left: 10, bottom: 10, right: 10))

// 가로·세로로 여러 뷰 배치 (등분 / 고유 크기)
parent.addSubViewAutoLayout(
    subviews: items,
    addType: .horizontal,   // or .vertical
    equally: true,
    edgeInsets: .zero,
    itemSpacing: 8
)

// Safe Area 안에 붙이기
view.addSubViewSafeArea(subView: content)

// 슈퍼뷰에 추가 후 체이닝
subview.added(to: parent)
```

Safe Area 앵커 단축: `safeTopAnchor`, `safeLeadingAnchor`, `safeBottomAnchor` 등

## 예제 프로젝트

| 화면 | 설명 |
|------|------|
| **제약 값 / 기본값** | 값 변경, Default 확인, `resetValue` |
| **make() 앵커** | edge, center, 이웃 뷰, baseline, relation |
| **비율** | `heightRatio` / `widthRatio` 변경, 접기와 펼치기 |
| **Gone** | `GoneType`별 `gone` / `goneRemove` |
| **우선순위** | 충돌하는 두 제약의 `priority()` 비교 |
| **서브뷰 배치** | `addSubViewAutoLayout` 가로, 세로, 단일, insert |
| **제약 제거** | `removeConstraint`, `removeSuperViewAllConstraints`, `removeAllConstraints` |
| **Safe Area** | `addSubViewSafeArea`, Safe Area 앵커, `addSubWindowControlGuide` |

<table>
  <tr>
    <td align="center"><img src="Images/demo-list.png" width="220" alt="예제 목록 화면"><br>예제 목록</td>
    <td align="center"><img src="Images/demo-anchor.png" width="220" alt="make() 앵커 화면"><br>make() 앵커</td>
    <td align="center"><img src="Images/demo-ratio.png" width="220" alt="비율 화면"><br>비율</td>
  </tr>
  <tr>
    <td align="center"><img src="Images/demo-priority.png" width="220" alt="우선순위 화면"><br>우선순위</td>
    <td align="center"><img src="Images/demo-remove.png" width="220" alt="제약 제거 화면"><br>제약 제거</td>
    <td align="center"><img src="Images/demo-safearea.png" width="220" alt="Safe Area 화면"><br>Safe Area</td>
  </tr>
</table>

```
Example-iOS/EasyConstraintTest.xcodeproj
```

Xcode에서 열고 시뮬레이터로 실행하면 됩니다. 패키지는 로컬 `EasyConstraints`를 참조합니다.

## 테스트

기능별 단위 테스트는 [`Tests/EasyConstraintsTests`](Tests/EasyConstraintsTests)에 있으며 Swift Testing을 사용합니다. 실행하려면 Xcode 16 이상이 필요합니다.  
Xcode에서 `Package.swift`를 열고 iOS 시뮬레이터를 선택한 뒤 **⌘U**를 누르거나, 터미널에서 실행합니다.

```bash
xcodebuild test -scheme EasyConstraints -destination 'platform=iOS Simulator,name=iPhone 17'
```

## 요구 사항

- iOS 12.0+
- Swift 5.5+
- UIKit

## 라이선스

[MIT](LICENSE)
