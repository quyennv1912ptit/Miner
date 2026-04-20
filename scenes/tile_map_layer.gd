extends TileMapLayer

@export var width := 200;
@export var height := 200;
@export var dirt_source_id: int = 2;
@export var stone_source_id: int = 9;
@export var coal_source_id: int = 0;
@export var gold_source_id: int = 4;
@export var diamond_source_id: int = 1;

var atlas_coord = Vector2i(0, 0)

var noise = FastNoiseLite.new();

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	noise.seed = randi();
	noise.frequency = 0.05;
	noise.noise_type = FastNoiseLite.TYPE_PERLIN;
	generate_world();
	generate_ores();
	
	var player = $"../Player"
	player.position = Vector2((width / 2) * 32 + 16, 16)

func generate_world():
	for x in range(width):
		for y in range(height):
				var noise_val = noise.get_noise_2d(float(x), float(y));	
				var cell_pos = Vector2i(x, y);
				if noise_val > 0.01:
					set_cell(cell_pos, stone_source_id, atlas_coord);
				else:
					set_cell(cell_pos, dirt_source_id, atlas_coord);

func generate_ores():
	spawn_veins(coal_source_id, 1000, 10, height, 5);
	spawn_veins(gold_source_id, 500, 40, height, 3);
	spawn_veins(diamond_source_id, 100, 70, height, 2);

func spawn_veins(ore_id: int, num_veins: int, min_y: int, max_y: int, max_vein_size: int):
	for i in range(num_veins):
		var start_x = randi_range(0, width - 1)
		var start_y = randi_range(min_y, max_y - 1)
		var current_pos = Vector2i(start_x, start_y)
		
		var current_vein_size = randi_range(1, max_vein_size)
		
		for j in range(current_vein_size):
			if get_cell_source_id(current_pos) == stone_source_id:
				set_cell(current_pos, ore_id, atlas_coord)

			var random_dir = randi_range(0, 3)
			if random_dir == 0:
				current_pos.x += 1
			elif random_dir == 1:
				current_pos.x -= 1
			elif random_dir == 2:
				current_pos.y += 1
			elif random_dir == 3:
				current_pos.y -= 1

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
