# 계층 구조, TabSection, Tab & Badge

N51va UI는 **5단계 계층 구조**로 동작합니다.

![사이드바 TabSection, 둥근 활성 필 및 LIVE 배지](./assets/showcase-bento.png)

```
Window
 └─ TabSection          -- 사이드바 그룹 헤더 (예: "OVERVIEW", "COMBAT", "SYSTEM")
     └─ Tab             -- 좌측 사이드바 메뉴 아이템 (+ 우측 Badge 카운터)
         └─ Route       -- 본문 상단 서브탭 페이지 (필요 시 중첩 route:Route() 지원)
             └─ Section -- 콘텐츠 카드 (Grid 배치 / 비율 너비 / 거대 MainIcon 지원)
                 ├─ Card -- Section 내부 소그룹 카드 (+ MainIcon 지원)
                 └─ Controls / Stat / Charts / Headings
```

> **참고:** 간단한 UI를 만들 때는 중간 계층을 생략할 수도 있습니다.
> - `Win:Tab(...)` — `TabSection` 없이 바로 탭 생성
> - `Tab:Section(...)` — 상단 탭바(`Route`) 없이 본문에 바로 섹션 생성

---

## 옵션 상속 규칙 (`NoSlide` & `AlignRows`)

상위 컨테이너에서 설정한 레이아웃 속성은 하위 컨테이너로 자동 상속되며, 하위에서 직접 재정의할 수 있습니다.

- **`NoSlide` 상속 순서**: `TabSection.NoSlide` → `Tab.NoSlide` → `Route.NoSlide` → `Section.NoSlide`
- **`AlignRows` 상속 순서**: `Window.AlignRows` *(기본 `true`)* → `TabSection.AlignRows` → `Tab.AlignRows` → `Route.AlignRows`

---

## `Win:TabSection(titleOrOpts, extraOpts?)`

좌측 사이드바에 대문자 섹션 헤더(예: `OVERVIEW`, `COMBAT`)를 만들고, 그 아래에 탭들을 묶습니다.

### 호출 형식 2가지

```lua
-- 방식 1: 문자열 + 옵션 테이블
local Overview = Win:TabSection("OVERVIEW", {
	NoSlide = true,
	AlignRows = true,
})

-- 방식 2: 테이블 하나로 전달
local Combat = Win:TabSection({
	Title = "COMBAT",
	NoSlide = false,
	AlignRows = true,
})
```

### 옵션

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Title` | `string` | `""` | 사이드바에 표시할 섹션 이름 (자동 대문자 변환) |
| `NoSlide` | `boolean` | `false` | 하위 `Tab`·`Section`의 내부 스크롤 끄고 내용에 맞춰 자동 확장 |
| `AlignRows` | `boolean` | `Win._alignRows` | 하위 `Tab`·`Route`의 같은 행 카드 바닥 높이 자동 맞춤 여부 |

### 메서드

| Method | Description |
| :--- | :--- |
| `sec:Tab(tabOpts)` | 이 그룹 아래에 새 `Tab` 생성 |
| `sec:SetTitle(newTitle)` | 사이드바 그룹 제목 실시간 변경 (자동 대문자) |
| `sec:SetNoSlide(enabled)` | 소속 모든 탭의 `NoSlide` 상태를 런타임에 일괄 변경 |
| `sec:SetAlignRows(enabled)` | 소속 모든 탭의 `AlignRows` 상태를 런타임에 일괄 변경 |

---

## `Tab` & 사이드바 `Badge`

각 `Tab`은 Orbit 스타일의 둥근 활성 필(`CornerRadius = 8`), 좌측 강조 인디케이터 바, 아이콘, 제목, 그리고 우측 알약 배지(`Badge`)를 가집니다.

> **자동 선택:** 윈도우에 처음 추가된 `Tab`은 자동으로 선택(`Select`)됩니다.

```lua
local Dash = Overview:Tab({
	Title = "Dashboard",
	Subtitle = "Live server telemetry & quick toggles",
	Icon = "layout-dashboard",
	Badge = "16",
	BadgeColor = Color3.fromRGB(34, 139, 76),
	NoSlide = true,
	AlignRows = true,
})
```

### 옵션

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Title` | `string` | `"Tab"` | 사이드바 및 본문 헤더 제목 |
| `Subtitle` | `string` | `nil` | 본문 제목 아래 설명 문구 |
| `Icon` | `string` | `"circle-dot"` | Lucide 아이콘 이름 (`rbxassetid://` URL도 허용) |
| `Badge` | `string \| number` | `nil` | 사이드바 우측 알약 배지 텍스트 (미지정 시 숨김) |
| `BadgeColor` | `Color3` | `rgb(34, 139, 76)` | 배지 배경 색상 |
| `NoSlide` | `boolean` | `TabSection` 상속 | 탭 내 섹션 스크롤 비활성화 여부 |
| `AlignRows` | `boolean` | `TabSection` 상속 | 행 높이 자동 맞춤 여부 |
| `Grid` | `table` | `nil` | 탭 전체 또는 기본 라우트에 적용할 12-Column Grid 설정 |

### 메서드

| Method | Description |
| :--- | :--- |
| `tab:Select(noAnim?)` | 해당 탭으로 전환 (`noAnim = true` 시 슬라이드 애니메이션 생략) |
| `tab:Route(routeOpts)` | 탭 내부 상단 네비게이션 라우트 페이지 생성 |
| `tab:Navigate(routeOrTitle)` | `Route` 객체 또는 `Title` 문자열로 최상위 라우트 전환 |
| `tab:Section(secOpts)` | 상단 라우트 바 없이 기본 페이지에 바로 `Section` 생성 |
| `tab:SetBadge(text, color?)` | 배지 텍스트와 색상을 실시간 갱신 (`nil` 또는 `""` 전달 시 숨김) |
| `tab:SetNoSlide(enabled)` | 탭 내 모든 라우트·섹션에 `NoSlide` 적용 |
| `tab:SetAlignRows(enabled)` | 탭 내 모든 라우트에 `AlignRows` 적용 |

### 배지 실시간 업데이트 예시

```lua
-- 플레이어 수나 알림 개수를 실시간 반영
Players.PlayerAdded:Connect(function()
	Dash:SetBadge(tostring(#Players:GetPlayers()), Color3.fromRGB(34, 139, 76))
end)

-- 경고 표시로 강조 변경 후 다시 숨기기
Dash:SetBadge("HOT", Color3.fromRGB(235, 87, 87))
task.wait(3)
Dash:SetBadge("") -- 숨김
```
