extends CharacterBody2D

@export var tilemap: TileMapLayer # Khai báo để Player biết TileMap nằm ở đâu
@export var tile_size: int = 32   # Kích thước 1 block của bạn (ví dụ 16x16)
@export var move_speed: float = 0.15 # Thời gian di chuyển/đào 1 block (giây)

var is_moving: bool = false

# Dùng _unhandled_input để bắt sự kiện bấm phím từng lần một (không phải đè phím)
func _unhandled_input(event: InputEvent) -> void:
	# Nếu đang di chuyển thì không nhận thêm lệnh để tránh bị kẹt tọa độ
	if is_moving: return
	
	var direction := Vector2.ZERO
	
	if event.is_action_pressed("ui_right"): direction = Vector2.RIGHT
	elif event.is_action_pressed("ui_left"): direction = Vector2.LEFT
	elif event.is_action_pressed("ui_down"): direction = Vector2.DOWN
	elif event.is_action_pressed("ui_up"): direction = Vector2.UP
	
	if direction != Vector2.ZERO:
		interact_and_move(direction)

func interact_and_move(dir: Vector2) -> void:
	is_moving = true
	
	# Tính toán tọa độ chính xác của ô tiếp theo
	var target_position = position + (dir * tile_size)
	
	if tilemap:
		# local_to_map: Chuyển đổi tọa độ pixel trên màn hình sang tọa độ [x, y] của TileMap
		var tile_coords = tilemap.local_to_map(target_position)
		
		# get_cell_source_id: Lấy ID của block. Nếu trả về -1 nghĩa là ô đó trống (void)
		var block_id = tilemap.get_cell_source_id(tile_coords)
		
		if block_id != -1:
			# XÓA BLOCK (Thay bằng void)
			tilemap.erase_cell(tile_coords)
			
			# (Tương lai bạn có thể thêm code cộng điểm/túi đồ ở đây dựa vào block_id)

	# Hiệu ứng di chuyển mượt mà sang ô mới
	var tween = create_tween()
	tween.tween_property(self, "position", target_position, move_speed)
	await tween.finished # Đợi di chuyển xong mới cho phép đi tiếp
	
	is_moving = false
