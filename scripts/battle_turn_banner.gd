extends Control
## 可复用的回合落币动画。round_number=0 时数字留空，运行时传入实际回合数。
signal finished
const COIN_FRONT := preload("res://assets/currency/s-coin.png")
const COIN_BACK := preload("res://assets/ui/battle/turn_banner/s-coin-back-v1.png")
const DESIGN_SIZE := Vector2(1280,720)
const DROP_TIME := 0.72
const SETTLE_TIME := 1.08
const DURATION := 2.8
@export var own_turn := true
@export var round_number := 0
@export var autoplay := false
@export var dim_background := true
var elapsed := 0.0
var playing := false
var font: SystemFont

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	font = SystemFont.new()
	font.font_names = PackedStringArray(["PingFang SC","Microsoft YaHei","Noto Sans CJK SC"])
	font.font_weight = 650
	if autoplay:
		play(round_number,own_turn)
	else:
		hide()

func play(number: int, player_turn: bool) -> void:
	round_number = maxi(0,number)
	own_turn = player_turn
	elapsed = 0.0
	playing = true
	show()
	queue_redraw()

func stop() -> void:
	var was_playing := playing
	playing = false
	hide()
	if was_playing:
		finished.emit()

func settled_texture() -> Texture2D:
	return COIN_FRONT if own_turn else COIN_BACK

func _process(delta: float) -> void:
	if not playing:
		return
	elapsed += delta
	if elapsed >= DURATION:
		stop()
	else:
		queue_redraw()

func _text(text: String, center: Vector2, pixels: int, color: Color) -> void:
	var origin := center - Vector2(font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x * 0.5,0)
	draw_string_outline(font,origin+Vector2(0,2),text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,5,Color(0.10,0.08,0.07,color.a))
	draw_string(font,origin,text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,color)

func _draw() -> void:
	if not playing or font == null:
		return
	var factor := minf(size.x / DESIGN_SIZE.x,size.y / DESIGN_SIZE.y)
	if factor <= 0.0:
		return
	var origin := (size - DESIGN_SIZE * factor) * 0.5
	draw_set_transform(origin,0.0,Vector2.ONE * factor)
	var opacity := minf(clampf(elapsed / 0.1,0.0,1.0),clampf((DURATION-elapsed)/0.24,0.0,1.0))
	if dim_background:
		draw_rect(Rect2(-origin/factor,size/factor),Color(0.055,0.045,0.04,0.46*opacity))
	var fall := clampf(elapsed / DROP_TIME,0.0,1.0)
	var center := Vector2(850 + 42.0*(1.0-fall),375 - 240.0*(1.0-fall*fall))
	var bounce := clampf((elapsed-DROP_TIME)/(SETTLE_TIME-DROP_TIME),0.0,1.0)
	if elapsed >= DROP_TIME:
		center.y -= absf(sin(bounce * TAU)) * 25.0 * (1.0-bounce)
	var final_angle := TAU * 3.0 + (0.0 if own_turn else PI)
	var angle := final_angle * (1.0-pow(1.0-fall,1.15))
	var squash_x := maxf(0.055,absf(cos(angle)))
	var squash_y := lerpf(1.0,0.72,smoothstep(DROP_TIME,SETTLE_TIME,elapsed))
	var face: Texture2D = COIN_FRONT if cos(angle) >= 0.0 else COIN_BACK
	if elapsed >= DROP_TIME:
		face = settled_texture()
		squash_x = 1.0
	var shadow_scale := lerpf(0.3,1.0,fall)
	draw_set_transform(origin+Vector2(850,426)*factor,0.0,Vector2(factor,0.18*factor))
	draw_circle(Vector2.ZERO,62.0*shadow_scale,Color(0.02,0.02,0.02,0.22*opacity*fall))
	var tilt := sin(bounce*TAU)*0.08*(1.0-bounce) if elapsed >= DROP_TIME else sin(angle)*0.08
	draw_set_transform(origin+center*factor,tilt,Vector2(squash_x,squash_y)*factor)
	draw_texture_rect(face,Rect2(-Vector2.ONE*90.0,Vector2.ONE*180.0),false,Color(1,1,1,opacity))
	draw_set_transform(origin,0.0,Vector2.ONE*factor)
	var text_alpha := smoothstep(SETTLE_TIME,SETTLE_TIME+0.22,elapsed) * opacity
	if text_alpha > 0.0:
		var rise := (1.0-text_alpha/maxf(opacity,0.001))*8.0
		var upper_color := Color(0.94,0.88,0.74,text_alpha)
		# 中间数字独立绘制；透明素材和空号预览均不烘焙具体数值。
		_text("第",Vector2(427,340+rise),36,upper_color)
		_text("回合",Vector2(615,340+rise),36,upper_color)
		if round_number > 0:
			var number_text := str(round_number)
			var number_size := mini(40,int(86.0/maxf(1.0,font.get_string_size(number_text,HORIZONTAL_ALIGNMENT_LEFT,-1,40).x)*40.0))
			_text(number_text,Vector2(507,340+rise),number_size,upper_color)
		_text("我方回合" if own_turn else "敌方回合",Vector2(535,411+rise),54,Color(1.0,0.94,0.80,text_alpha))
	draw_set_transform(Vector2.ZERO,0.0)
