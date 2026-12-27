# 燼潮戰記 Ember Tide

原創中世紀奇幻無雙動作遊戲，用 Godot 4.7.2 製作。手機和電腦都能玩，橫向畫面。

**安裝：** <https://off88off88.github.io/ember-tide/>（會依裝置給你合適的安裝檔）

## 玩法

- 三個職業：霜誓騎士雷昂、星燼法師賽勒斯、風葉遊俠伊爾文，進度各自獨立。
- 從燼霄塔第 1 層打到第 100 層。第 1、11、21…91 層是休息處，可存檔、補給、強化裝備；第 10、20…100 層各有一隻魔王。
- 裝備有 6 個部位、5 種稀有度。相同的裝備會疊在一起，多出來的就是強化材料；5 件多餘的可合成 1 件更高稀有度。
- 倒下會回到上一個休息處，等級、裝備與燼晶都保留。

- 每個戰鬥樓層的形狀、地標、障礙、機關與天氣都不同（`scripts/zones.gd` 的 `recipe`）。
- 換上不同裝備，外觀會跟著變（`scripts/style.gd`）。

| 動作 | 電腦 | 手把 | 手機 |
|---|---|---|---|
| 移動 | WASD／方向鍵 | 左搖桿 | 左半邊拖曳 |
| 攻擊 J K U I | J、K、U、I（或滑鼠左右鍵、Q、E） | X、Y、LB、RB | 右下四顆 |
| 跑步 | 按住 Shift 或快點兩下方向 | 按住 B | 搖桿推到底一會兒 |
| 跳躍 | 空白 | A | 躍 |
| 閃避 | L 或點一下 Shift | B | 閃 |
| 大招 | O（或 R） | RT | 絕 |
| 藥水、互動 | H、F | 十字鍵上、X | 藥瓶、畫面提示 |

四個攻擊鍵依「上一鍵、這一鍵」接出不同招式，第四下是收尾招，另有六組奧義；跑步中與空中各有四招。遊戲內「暫停 → 招式表」有完整列表，資料在 `scripts/moves.gd`。

## 開發

用 Godot 4.7.2 開啟 `project.godot`。美術由 `scripts/` 內的程式產生，音樂與音效由 `tools/make_audio.py` 合成。改了遊戲文字後要重跑 `tools/make_fonts.py`，否則新字會缺字。

自動試玩：`godot --headless --fixed-fps 30 -- --smoke --hero=knight --from=1 --to=11`；加 `--plan=moves` 逐招測試、`--plan=unique` 檢查樓層不重複。

推送到 `main` 會自動試玩、打包、發佈（`.github/workflows/build.yml`）。Android 簽章需要在存放庫設定兩個 Actions secrets：`ANDROID_KEYSTORE_B64`、`ANDROID_KEYSTORE_PASSWORD`。

字型為 Noto Sans TC 與 Noto Serif TC 的子集，採 SIL OFL 1.1 授權（`assets/fonts/OFL.txt`）。
