class_name Foe
extends RefCounted
## 單一敵人的狀態。畫面由 Horde 統一繪製。

enum { SPAWN, CHASE, WINDUP, SWING, HURT, AIR, DOWN, DEAD, RUSH, BURROW, BROKEN }

var type := 0
var id := 0
var hits := 0             # 挨過幾下，供測試統計
var d: Dictionary
var pos := Vector3.ZERO
var vel := Vector3.ZERO
var yaw := 0.0
var hp := 1.0
var max_hp := 1.0
var atk := 1.0
var state := SPAWN
var t := 0.0
var phase := 0.0
var swing := 0.0
var flash := 0.0
var glow := 0.0
var burn_out := 0.0
var size := 1.0
var pitch := 0.0
var spin := 0.0
var cd := 0.0
var side := 1.0
var ring := 3.0
var boss := false
var elite := false        # 不會被輕易打飛
var champ := false        # 強化種
var poise := 0.0
var frozen := 0.0
var burning := 0.0
var burn_tick := 0.0
var attack_id := 0        # 避免同一招重複命中
var pattern := 0
var enraged := false
var aim := Vector3.ZERO    # 出招時鎖定的位置
var from := Vector3.ZERO
var fly := false           # 平常飛在半空
var shield := false        # 正面擋招，重擊才打得破
var touched := false       # 這次衝刺已經撞到人
var broken_t := 0.0


func alive() -> bool:
	return state != DEAD


## 鑽在地下時打不到
func hidden() -> bool:
	return state == BURROW
