# 알림 시스템 (Notify Stack / Overlap / 스팸 병합)

`Win:Notify(opts)`는 우측 하단에 애니메이션 토스트 알림을 띄웁니다. 게임 루프나 FPS 모니터에서 실수로 초당 수십~수백 번 호출되더라도 화면을 도배하지 않도록 **자동 중복 병합(`MaxDuplicates`)** 을 기본 탑재하고 있습니다.

![토스트 알림 예시](./assets/notify-toast.png)

![알림 설정 센터 (Stack/Overlap, 지속 시간, 중복 병합)](./assets/settings-theme.png)

---

## 표시 모드 2가지

- **`Mode = "Stack"` *(기본)***: 새 알림이 아래에 나타나고 기존 알림을 부드럽게 위로 밀어 올립니다.
- **`Mode = "Overlap"`**: 여러 알림이 우하단 카드 덱(Deck) 형태로 살짝씩 겹쳐 쌓입니다.

---

## 스팸 방지 및 중복 병합 (`MaxDuplicates`)

동일한 `Id`(미지정 시 `Title`)로 알림이 `MaxDuplicates`*(기본 `3`)* 회 이상 연속 호출되면, **더 이상 새 알림 카드를 생성하지 않고 기존 카드 1개로 병합**하여 우측 상단 `×N` 카운터 배지와 메시지, 만료 타이머만 제자리에서 갱신합니다.

```lua
-- 예: 루프 안에서 120번 연속 호출해도 화면에는 카드 1장("×120")만 유지됩니다.
for i = 1, 120 do
	Win:Notify({
		Id = "fps_live",
		Title = "FPS Monitor",
		Message = string.format("Frame #%d — %d FPS", i, 60),
		Icon = "activity",
		Mode = "Stack",
		Duration = 3.5,
		MaxDuplicates = 3,
		Color = Color3.fromRGB(52, 199, 89),
	})
end
```

---

## `Win:Notify(opts)` 전체 옵션

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Id` | `string` | `Title` | 중복 병합을 판별하는 고유 키 |
| `Title` | `string` | `"Notification"` | 알림 제목 |
| `Message` | `string` | `""` | 알림 본문 (`Content`, `Text` 별칭도 지원) |
| `Icon` | `string` | `nil` | 좌측 Lucide 아이콘 이름 |
| `Mode` | `string` | `"Stack"` | `"Stack" \| "Overlap"` (`Style` 별칭 지원) |
| `Duration` | `number` | `3.5` | 자동 사라짐 대기 시간(초) |
| `MaxDuplicates` | `number` | `3` | 같은 `Id`/`Title` 병합 임계치 |
| `Color` | `Color3` | `Theme.Accent` | 좌측 강조 바 및 아이콘 포인트 색상 (`Accent` 별칭 지원) |

### 알림 전체 삭제

```lua
Win:ClearNotifications()
```
