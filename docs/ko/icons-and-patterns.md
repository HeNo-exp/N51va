# Lucide 아이콘 & 실전 패턴 / FAQ

---

## Lucide 아이콘 사용법

N51va는 최초 로드 시 `lucide-roblox`(`v0.1.3`) 아틀라스를 `getgenv().__N51vaLucide`에 캐싱해 두고, 문자열 아이콘 이름을 자동으로 찾아 렌더링합니다.

### 지원하는 입력 형식 3가지

1. **Lucide 아이콘 이름**: `"crosshair"`, `"layout-dashboard"`, `"shield-check"`, `"activity"`, `"users"`, `"zap"`, `"bell"`, `"settings"`, `"palette"`, `"navigation"`, `"eye"`, `"sliders-horizontal"` 등
2. **접두사/내장 별칭**: `"lucide/crosshair"` 또는 내장 별칭(`aimbot`, `visuals`, `misc`, `grid`, `config`, `dots`, `chart`, `bar`, `dot`, `n51`)
3. **직접 이미지 URL**: `"rbxassetid://12345678"` 또는 `"https://..."`

> **해상도 자동 선택:** `48px` 이하 일반 아이콘은 48px 아틀라스를, `MainIcon`처럼 `48px`를 초과하는 대형 아이콘은 **256px 고해상도 아틀라스**를 자동 선택하므로 확대해도 흐려지지 않습니다.

---

## 실전 디자인 & 코드 베스트 프랙티스

### 1) 대시보드 12-Column Grid 황금 비율 예시

`Size = UDim2.fromOffset(900, 680)` 기준으로 `RowHeight = 29, Gap = 10`을 주면 스크롤 없이 한 화면에 깔끔하게 3행이 들어옵니다.

- **1행 (`y = 0, h = 3`)**: `4 + 4 + 4` 3열 KPI `Stat` + 우측 컬러 `MainIcon` (`Size = 82`, `Opacity = 0.16`)
- **2행 (`y = 3, h = 5`)**: `7 + 5` 비대칭 차트 (`BarChart` 120px + `DonutChart` 104px)
- **3행 (`y = 8, h = 5`)**: `4 + 8` 빠른 토글(`Quick Switches`) + 추이 선그래프(`LineChart` 82px + `ButtonRow`)

### 2) 중복 실행 방지 (Cleanup)

개발/테스트 중 스크립트를 여러 번 다시 실행할 때는 반드시 기존 창을 먼저 정리하세요.

```lua
if getgenv and getgenv().__MyHubWindow then
	pcall(function()
		getgenv().__MyHubWindow:Destroy()
	end)
end
```

### 3) 일반 맵에서도 안전하게 로드하기 (`WaitForChild` 주의)

특정 게임 오브젝트(`workspace:WaitForChild(...)`)가 존재하지 않는 맵에서 테스트할 경우 UI 생성 코드가 실행되기 전에 무한 대기(Yield)에 걸릴 수 있습니다. 게임 전용 인스턴스는 `FindFirstChild`나 `task.spawn` 안에서 대기하고, UI 빌드 함수가 막히지 않게 분리하세요.

---

## 자주 묻는 질문 (FAQ)

### Q. `Grid` 모드에서 카드 제목이나 버튼이 위아래로 조금 잘려요.
`Grid` 카드의 높이 `h`보다 내부 컨트롤 높이가 커서 자동 스크롤이 켜진 상태입니다.
- 해당 카드의 `h` 값을 `1` 늘리거나,
- 안쪽 차트(`BarChart` / `LineChart`)의 `Height`를 `10~20px` 줄여서 카드 높이에 맞춰주세요.

### Q. `Route`에 `Grid`를 줬는데 적용이 안 돼요.
`Grid` 레이아웃은 **하위 중첩 `route:Route()`가 없는 말단 Route(또는 Tab)** 에서만 동작합니다. 중첩 라우팅을 쓰고 있다면 그 안의 자식 `Route`에 `Grid`를 지정하세요.

### Q. GitHub `raw.githubusercontent.com` 링크가 바로 업데이트되지 않아요.
GitHub Raw CDN은 `main` 브랜치 URL을 약 5분간 캐싱합니다. 즉시 최신 버전을 테스트하려면 URL의 `main` 자리에 **커밋 해시**(예: `e622b8e`)를 넣으세요.
