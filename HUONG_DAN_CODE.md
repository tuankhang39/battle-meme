# Battle Meme - Hướng dẫn Code

Game **Meme Battle Royale 2D**: sinh tồn trên map, team 4 người, 4 class, mỗi meme 3 chiêu, nhặt đồ, zone thu hẹp.

## Bắt đầu nhanh

1. Tải **Godot 4.3+**: https://godotengine.org
2. Mở Godot → **Import** → chọn thư mục `battle-meme` → chọn `project.godot`
3. Nhấn **F5** (Play)

### Điều khiển
| Phím | Chức năng |
|------|-----------|
| WASD | Di chuyển |
| J | Skill 1 - Banana Slap |
| K | Skill 2 - Peel Trap (placeholder) |
| L | Skill 3 - Banana Barrage (placeholder) |

---

## Cấu trúc project

```
battle-meme/
├── project.godot          # Cấu hình game + input + physics layers
├── data/characters/       # Stats từng meme (CharacterData)
├── scenes/
│   ├── main.tscn          # Scene gốc
│   ├── entities/          # Player, Bot
│   ├── world/             # Map, loot, zone
│   ├── vfx/               # Hiệu ứng chiêu thức
│   └── ui/                # HUD
└── scripts/
    ├── autoload/          # GameManager (singleton)
    ├── components/        # Health, Skill, Hitbox, Hurtbox
    ├── entities/          # Player, Bot logic
    ├── combat/            # Projectile
    ├── world/             # Loot, Zone, GameWorld
    ├── vfx/               # AnimatedSpriteVFX
    ├── ui/                # HUD
    └── resources/         # CharacterData resource
```

---

## Kiến trúc hệ thống

```mermaid
flowchart TB
    subgraph Input
        WASD[WASD / Skill JKL]
    end

    subgraph Player
        P[Player.gd]
        SK[SkillComponent]
        HP[HealthComponent]
        HB[HitboxComponent]
        HU[HurtboxComponent]
    end

    subgraph World
        GW[GameWorld]
        Z[BattleZone]
        L[LootItem]
        B[Bot AI]
    end

    subgraph UI
        HUD[HUD - máu + cooldown]
        GM[GameManager]
    end

    WASD --> P
    P --> SK
    SK --> HB
    SK --> VFX[VFX Scene]
    HB --> HU
    HU --> HP
    GW --> P
    GW --> B
    GW --> L
    GW --> Z
    Z --> HP
    HP --> HUD
    SK --> HUD
    HP --> GM
```

---

## Các hệ thống chính

### 1. CharacterData (stats + skill)

File: `data/characters/banana_cat.tres`

Mỗi meme là 1 file `.tres`:
- Class: Tanker / Assassin / Shooter / Mage
- Máu, tốc độ
- 3 skill: tên, cooldown, damage, scene VFX

**Thêm meme mới:**
1. Duplicate `banana_cat.tres` → đổi tên (ví dụ `doge.tres`)
2. Sửa stats trong Inspector
3. Gán scene VFX cho skill 1/2/3

### 2. Player (di chuyển + đánh)

File: `scripts/entities/player.gd`

Luồng:
1. Đọc input WASD → `velocity` + animation walk/run
2. J/K/L → `SkillComponent.try_use_skill()`
3. Skill 1 không có scene → gọi `play_melee_attack()` (đánh cận chiến)
4. Skill có scene → spawn VFX/projectile tại vị trí player

### 3. SkillComponent

File: `scripts/components/skill_component.gd`

- Quản lý cooldown 3 skill
- Emit signal cho HUD cập nhật
- Spawn scene chiêu hoặc fallback melee

### 4. Combat (Hitbox / Hurtbox)

| Layer | Tên | Dùng cho |
|-------|-----|----------|
| 4 | hitbox | Vùng gây damage |
| 5 | hurtbox | Vùng nhận damage |
| 7 | projectile | Đạn / vật ném |

**Hitbox** va chạm **Hurtbox** → trừ máu qua `HealthComponent`.

### 5. VFX chiêu thức

File: `scripts/vfx/animated_sprite_vfx.gd`

**Gắn sprite Gemini vào game:**

1. Cắt 8 frame cùng kích cỡ (Photopea, Fixed Size)
2. Import vào `assets/vfx/banana_slash/` (frame_01.png … frame_08.png)
3. Tạo **SpriteFrames** trong Godot:
   - Chọn `AnimatedSprite2D` → SpriteFrames → New SpriteFrames
   - Add animation `default`, loop = off
   - Kéo 8 frame vào, FPS ~ 12
4. Gán vào scene `scenes/vfx/banana_slash_vfx.tscn`
5. Trong `banana_cat.tres` → `skill_3_scene` = scene VFX đó

**Prompt Gemini đã dùng** (8 frame, 1 hàng ngang):
```
2D cartoon banana explosion VFX, horizontal sprite sheet, exactly 8 frames in a single row...
```

### 6. Battle Zone (vòng bo)

File: `scripts/world/battle_zone.gd`

- Vòng tròn an toàn thu nhỏ mỗi 8 giây
- Player ngoài vòng → mất máu theo giây
- Vẽ vòng bằng `_draw()`

### 7. Loot

File: `scripts/world/loot_item.gd`

- HEALTH: hồi máu
- ARMOR / DAMAGE_BOOST / SKILL_CHARGE: mở rộng sau

### 8. Bot AI (tạm thời)

File: `scripts/entities/bot.gd`

- Tìm player gần nhất → đuổi + đánh skill 1
- Không có target → đi lang thang

---

## Lộ trình phát triển (theo thứ tự)

### Giai đoạn 1 – Prototype (đang làm) ✅
- [x] Di chuyển + camera
- [x] Skill + cooldown
- [x] Máu + chết
- [x] Hitbox cơ bản
- [x] Loot + zone
- [x] Bot đơn giản
- [ ] Thay placeholder bằng sprite Banana Cat thật

### Giai đoạn 2 – Nội dung
- [ ] 3 chiêu Banana Cat đầy đủ (Peel Trap = projectile + slow, Ultimate = AoE)
- [ ] Thêm 8–12 meme (mỗi class 2–3 con)
- [ ] Inventory + trang bị nhặt được
- [ ] UI chọn nhân vật

### Giai đoạn 3 – Battle Royale thật
- [ ] Team 4 người (3 bot + 1 player hoặc co-op)
- [ ] Spawn ngẫu nhiên trên map lớn
- [ ] Match flow: lobby → drop → zone → win
- [ ] Multiplayer (Nakama / Steam / ENet) – **để cuối cùng**

---

## Gắn sprite nhân vật Banana Cat

1. Export từ PixelLab: Idle, Walk, Attack, Die (PNG từng frame hoặc spritesheet)
2. Import vào `assets/characters/banana_cat/`
3. Mở `scenes/entities/player.tscn`
4. Chọn `AnimatedSprite2D` → tạo SpriteFrames:
   - `idle` – loop
   - `walk` hoặc `run` – loop
   - `attack` – không loop
   - `hurt` – không loop
   - `die` – không loop
5. Xóa dòng placeholder trong `player.gd` (phần `SpritePlaceholder.build_character_frames`) khi đã có art thật

**Style cartoon** (bold outline, cel shading) khớp với VFX Gemini đã tạo.

---

## Thêm skill mới (ví dụ Peel Trap)

### Bước 1: Tạo scene projectile
```gdscript
# scenes/skills/peel_trap.tscn
# Root: Area2D + script peel_trap.gd
# - Hình vỏ chuối
# - Va chạm → slow/stun enemy
# - Tồn tại 5 giây trên đất
```

### Bước 2: Script
```gdscript
extends Area2D

@export var slow_duration := 2.0

func setup(owner_node: Node2D, facing: Vector2, damage: float) -> void:
    global_position = owner_node.global_position + facing * 40.0
    # spawn VFX landing...

func _on_body_entered(body):
    if body.has_method("apply_status"):
        body.apply_status("slip", slow_duration)
```

### Bước 3: Gán vào CharacterData
- `banana_cat.tres` → `skill_2_scene` = `peel_trap.tscn`

---

## 4 Class – gợi ý balance

| Class | Máu | Tốc độ | Skill 1 | Skill 2 | Skill 3 |
|-------|-----|--------|---------|---------|---------|
| Tanker | 150 | 180 | Đấm | Khiên | Taunt AoE |
| Assassin | 80 | 280 | Dash slash | Stealth | Burst ult |
| Shooter | 90 | 220 | Bắn | Trap | Rain bullets |
| Mage (Banana Cat) | 90 | 220 | Slap | Peel | Barrage |

Tạo file `.tres` riêng, chỉnh số trong Inspector, không cần sửa code.

---

## Bản quyền meme (nhắc lại)

- ✅ Tự viết story, tự design skill, art riêng
- ✅ Lấy cảm hứng thể loại (BR, class, meme culture)
- ❌ Không copy tên/logo/asset game gốc
- ❌ Không dùng tên thương hiệu chính xác nếu bán thương mại (Pepe, Doge… cần cẩn thận – nên đặt tên biến thể riêng)

---

## Học Godot cho project này

**Tiếng Việt:**
- YouTube: "Godot 4 2D tutorial tiếng Việt"
- Docs: https://docs.godotengine.org/en/stable/

**Chủ đề cần học theo thứ tự:**
1. Scene + Node + Script GDScript cơ bản
2. CharacterBody2D + move_and_slide
3. AnimatedSprite2D + SpriteFrames
4. Area2D collision (hitbox)
5. Signals
6. Autoload (singleton)
7. TileMap (map thật sau này)
8. Multiplayer (cuối cùng)

---

## Câu hỏi thường gặp

**Q: Game không chạy?**
- Kiểm tra Godot 4.3+, mở đúng `project.godot`
- Xem tab Output / Debugger lỗi đỏ

**Q: Skill không gây damage?**
- Kiểm tra Hurtbox/Hitbox layer (4 và 5)
- Đảm bảo `monitoring = true` khi đánh

**Q: Làm sao split sprite sheet 8 frame cùng size?**
- Photopea → Rectangular Marquee → Fixed Size (lấy size frame lớn nhất)
- Export từng frame PNG
- Hoặc generate lại với prompt "8 frames in a single row, evenly spaced"

**Q: Multiplayer khi nào?**
- Sau khi 1 map + 4 meme + bot + balance ổn
- Dùng Nakama hoặc Godot ENet cho LAN trước

---

## File quan trọng cần đọc trước

1. `scripts/entities/player.gd` – logic người chơi
2. `scripts/components/skill_component.gd` – hệ thống skill
3. `scripts/world/game_world.gd` – spawn + match
4. `data/characters/banana_cat.tres` – data nhân vật mẫu

Chúc bạn build vui! 🍌🐱
