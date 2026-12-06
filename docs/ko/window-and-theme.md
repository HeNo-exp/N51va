# Window API, 테마 토큰, 검색(Ctrl+F) & Flags

![Window 제어, 실시간 테마 ColorPicker 및 Ctrl+F 검색바](./assets/settings-theme.png)

---

## `N51va:Window(opts)` 옵션

```lua
local Win = N51va:Window({
	Name = "PrecisionHubUI",                 -- ScreenGui 이름 (기본 "N51vaUI")
	Title = "Precision Hub",                 -- 상단 제목
	Subtitle = "Prison Life • by 2knw",      -- 제목 아래 소제목
	Version = "v0.6.8",                      -- 버전 배지 텍스트
	Logo = "crosshair",                      -- 좌상단 Lucide 아이콘 (기본 "hexagon")
	Search = true,                           -- 상단 검색창 + Ctrl+F 단축키 활성화
	Size = UDim2.fromOffset(900, 680),       -- 초기 창 크기 (우하단 드래그 리사이즈 가능)
	Position = UDim2.fromScale(0.5, 0.5),    -- 초기 창 위치
	ToggleKey = Enum.KeyCode.RightControl,   -- 창 열기/숨기기 단축키
	User = true,                             -- 좌하단 LocalPlayer 아바타 + 닉네임 푸터
	AlignRows = true,                        -- 행 높이 자동 맞춤 기본값
	Theme = {
		Accent = Color3.fromRGB(0, 122, 255),
	},
})
```

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Name` | `string` | `"N51vaUI"` | 생성되는 `ScreenGui.Name` |
| `Title` | `string` | `"N51va"` | 창 헤더 메인 제목 |
| `Subtitle` | `string` | `nil` | 제목 아래 소제목 |
| `Version` | `string` | `nil` | 제목 옆 모노스페이스 버전 배지 |
| `Logo` | `string` | `"hexagon"` | 좌상단 아이콘 |
| `Search` | `boolean` | `true` | 상단 `Search features...` + `Ctrl+F` 검색바 |
| `Size` | `UDim2` | `UDim2.fromOffset(760, 520)` | 창 크기 (드래그 리사이즈 가능) |
| `Position` | `UDim2` | `UDim2.fromScale(0.5, 0.5)` | 창 위치 |
| `ToggleKey` | `Enum.KeyCode` | `Enum.KeyCode.RightControl` | 창 숨김/복구 단축키 |
| `User` | `boolean` | `true` | 좌하단 `LocalPlayer` 프로필 푸터 표시 여부 |
| `AlignRows` | `boolean` | `true` | 모든 하위 `TabSection`/`Tab`/`Route`의 `AlignRows` 기본값 |
| `Theme` | `table` | `N51va.DefaultTheme` | 테마 토큰 오버라이드 |

---

## 창 제어 및 메타데이터 메서드

| Method / Property | Description |
| :--- | :--- |
| `Win:Show()` / `Win:Hide()` | 창 표시 / 숨김 (`Hide()` 시 화면 상단에 드래그 가능한 **복구 알약(RestorePill)** 표시) |
| `Win:ToggleVisibility()` / `Win:SetVisible(bool)` | 가시성 토글 또는 직접 지정 |
| `Win:Close()` / `Win:Destroy()` | 모든 이벤트 연결 해제 및 `ScreenGui` 완전 제거 |
| `Win:SetTitle(s)` / `Win:SetSubtitle(s)` / `Win:SetVersion(s)` | 상단 제목·부제·버전 배지 실시간 수정 |
| `Win:SetAccent(color3)` | 강조색(`Accent`) 및 토글 활성 색상(`TrackOn`) 실시간 변경 |
| `Win:SetTextColor(primary, secondary?, muted?)` | 모든 텍스트 계열 색상 실시간 변경 (`secondary`/`muted` 생략 시 `primary` 기반 자동 파생) |
| `Win:SetTheme(overrides)` | `Theme` 토큰 여러 개를 한 번에 실시간 업데이트 |
| `Win.Flags` | `Flag` 옵션이 지정된 모든 컨트롤 값 테이블 |
| `Win.Theme` | 현재 적용 중인 테마 테이블 |
| `Win.MainFrame` / `Win.ScreenGui` | 생성된 Roblox GUI 루트 인스턴스 |

---

## `DefaultTheme` 전체 토큰 목록

`N51va:Window({ Theme = { ... } })` 또는 `Win:SetTheme({ ... })`에 아래 키를 넘길 수 있습니다.

| Token | Default | Role |
| :--- | :--- | :--- |
| `WindowBg` | `rgb(17, 17, 20)` | 창 메인 배경 및 사이드바 |
| `ContentBg` | `rgb(12, 12, 14)` | 본문 콘텐츠 영역 및 차트 내부 배경 |
| `CardBg` | `rgb(22, 22, 26)` | `Section` 카드 배경 |
| `SubCardBg` | `rgb(26, 26, 31)` | `Card`(중첩 서브카드) 배경 |
| `ControlBg` | `rgb(30, 30, 36)` | 버튼·드롭다운·슬라이더 박스 배경 |
| `ControlHover` | `rgb(40, 40, 48)` | 호버 시 컨트롤 배경 |
| `PopupBg` | `rgb(20, 20, 24)` | 드롭다운·컬러피커 팝업 배경 |
| `Border` / `BorderHover` | `rgb(44,44,52)` / `rgb(74,74,86)` | 외곽선 색상 |
| `Divider` | `rgb(36, 36, 42)` | 구분선 색상 |
| `TrackOff` / `TrackOn` | `rgb(46,46,52)` / `rgb(228,228,231)` | 토글/슬라이더 트랙 색상 (`Accent` 지정 시 `TrackOn` 자동 추적) |
| `Accent` | `rgb(255, 255, 255)` | 포인트 강조 색상 |
| `Thumb` | `rgb(255, 255, 255)` | 토글/슬라이더 손잡이 색상 |
| `TextPrimary` / `TextSecondary` / `TextMuted` | `rgb(244..)` / `rgb(198..)` / `rgb(154..)` | 3단계 텍스트 대비 팔레트 |
| `Danger` | `rgb(235, 87, 87)` | 위험(`Style = "Danger"`) 버튼 색상 |
| `CornerRadius` | `10` | 창/카드 기본 라운드 반경(px) |
| `Font` / `FontBold` / `MonoFont` | `GothamMedium` / `GothamBold` / `Code` | 폰트 패밀리 |

---

## 검색 (`Ctrl+F`) & `Flags` 활용

- **실시간 검색**: 상단 검색바를 클릭하거나 창이 열려 있을 때 **`Ctrl+F`** 를 누르면 즉시 검색 입력에 포커스됩니다. 현재 탭의 `Section`과 각 컨트롤 제목을 대소문자 없이 필터링하며, `Section` 레이아웃(`Grid` / `AlignRows` / `Masonry`)도 자동으로 재정렬됩니다.
- **`Win.Flags` 저장/불러오기**: 각 컨트롤에 `Flag = "AutoReload"` 등을 지정해 두면 `Win.Flags["AutoReload"]`에서 언제든 최신 값을 읽을 수 있습니다.
