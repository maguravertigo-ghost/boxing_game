## Система рейтинга для боксёров
class_name Rating_System_class
extends Node

# === ПАРАМЕТРЫ ===
const RANDOM_FACTOR: float = 0.08
const MAX_CHALLENGE_GAP: int = 5
const MAX_SCORE_GAP: float = 0.20
const CHAMPION_BONUS: int = 2

# === ДАННЫЕ ===
var rating_indexes: Array[int] = []  # Массив индексов в G.BOXERS_DATA
var player_index: int = -1
var champion_index: int = -1
var player_boxer_id: String = ""

func _ready() -> void:
	G.RATING_SYSTEM = self

# === ПЕРВИЧНАЯ ГЕНЕРАЦИЯ РЕЙТИНГА ===
func generate_rating() -> void:
	rating_indexes.clear()
	player_boxer_id = G.PLAYER_DATA.CAREER.Boxer_Data_link.path_name
	player_index = -1
	champion_index = -1
	
	# Создаём массив индексов
	var temp_indexes: Array[int] = []
	for i in range(G.BOXERS_DATA.size()):
		if not G.BOXERS_DATA[i].hidden:
			temp_indexes.append(i)
			if G.BOXERS_DATA[i].path_name == player_boxer_id:
				player_index = temp_indexes.size() - 1
	
	# Сортируем индексы
	_sort_indexes(temp_indexes)
	
	rating_indexes = temp_indexes
	
	if rating_indexes.size() > 0:
		champion_index = rating_indexes[0]
		_assign_rating_points()

# === ОПТИМИЗИРОВАННАЯ СОРТИРОВКА ===
func _sort_indexes(indexes: Array[int]) -> void:
	# Сортировка пузырьком или стандартная с кастомным компаратором
	indexes.sort_custom(_compare_indexes)

func _compare_indexes(a: int, b: int) -> bool:
	var a_score: float = _calculate_score(G.BOXERS_DATA[a])
	var b_score: float = _calculate_score(G.BOXERS_DATA[b])
	
	# Добавляем случайность (±8%)
	a_score *= (1.0 + randf_range(-RANDOM_FACTOR, RANDOM_FACTOR))
	b_score *= (1.0 + randf_range(-RANDOM_FACTOR, RANDOM_FACTOR))
	
	return a_score > b_score

func _calculate_score(boxer: Boxer_DATA_class) -> float:
	return boxer.strength * 1.5 + boxer.health * 1.2 + boxer.chin * 1.0 + boxer.recovery * 0.8

func _assign_rating_points() -> void:
	if rating_indexes.is_empty():
		return
	
	G.BOXERS_DATA[champion_index].rating_points = 100 + CHAMPION_BONUS
	
	var points: int = 98
	for i in range(1, rating_indexes.size()):
		var idx: int = rating_indexes[i]
		G.BOXERS_DATA[idx].rating_points = points
		points -= 1
		if points < 1:
			points = 1

# === ПОЛУЧЕНИЕ ДАННЫХ ===
func get_rating_indexes() -> Array[int]:
	return rating_indexes

func get_boxer_by_position(pos: int) -> Boxer_DATA_class:
	if pos < 1 or pos > rating_indexes.size():
		return null
	return G.BOXERS_DATA[rating_indexes[pos - 1]]

func get_player_position() -> int:
	for i in range(rating_indexes.size()):
		if rating_indexes[i] == player_index:
			return i + 1
	return -1

func get_champion() -> Boxer_DATA_class:
	if champion_index == -1:
		return null
	return G.BOXERS_DATA[champion_index]

func is_player_champion() -> bool:
	return champion_index == player_index

# === ПРОВЕРКА ВЫЗОВА ===
func can_challenge(player_pos: int, opponent_pos: int) -> bool:
	if player_pos <= 1 or opponent_pos >= player_pos:
		return false
	if player_pos - opponent_pos > MAX_CHALLENGE_GAP:
		return false
	
	var player_idx: int = rating_indexes[player_pos - 1]
	var opponent_idx: int = rating_indexes[opponent_pos - 1]
	var player_score: float = _calculate_score(G.BOXERS_DATA[player_idx])
	var opponent_score: float = _calculate_score(G.BOXERS_DATA[opponent_idx])
	
	return abs(player_score - opponent_score) / player_score <= MAX_SCORE_GAP

func get_available_opponents(player_pos: int) -> Array[int]:
	var opponents: Array[int] = []
	
	if player_pos <= 1:
		return opponents
	
	var player_idx: int = rating_indexes[player_pos - 1]
	var player_score: float = _calculate_score(G.BOXERS_DATA[player_idx])
	
	for i in range(player_pos - 1):
		var gap: int = player_pos - (i + 1)
		if gap > MAX_CHALLENGE_GAP:
			continue
		
		var opp_idx: int = rating_indexes[i]
		var opp_score: float = _calculate_score(G.BOXERS_DATA[opp_idx])
		var score_diff: float = abs(player_score - opp_score) / player_score
		
		if score_diff <= MAX_SCORE_GAP:
			opponents.append(i + 1)
	
	return opponents

# === ОБНОВЛЕНИЕ ПОСЛЕ БОЯ ===
func update_rating_after_fight(player_won: bool, player_pos: int, opponent_pos: int) -> void:
	if player_won:
		var player_idx: int = rating_indexes[player_pos - 1]
		var opponent_idx: int = rating_indexes[opponent_pos - 1]
		
		# Сдвигаем всех между ними вниз
		for i in range(opponent_pos - 1, player_pos - 1):
			rating_indexes[i + 1] = rating_indexes[i]
		
		rating_indexes[opponent_pos - 1] = player_idx
		
		# Обновляем очки
		var player_points: int = G.BOXERS_DATA[opponent_idx].rating_points
		G.BOXERS_DATA[player_idx].rating_points = player_points
		
		if opponent_pos == 1:
			champion_index = player_idx
			G.BOXERS_DATA[player_idx].rating_points += CHAMPION_BONUS
		
		G.BOXERS_DATA[opponent_idx].rating_points = max(1, player_points - 1)
		
	else:
		if player_pos < rating_indexes.size():
			var player_idx: int = rating_indexes[player_pos - 1]
			var next_idx: int = rating_indexes[player_pos]
			
			rating_indexes[player_pos - 1] = next_idx
			rating_indexes[player_pos] = player_idx
			
			G.BOXERS_DATA[player_idx].rating_points = max(1, G.BOXERS_DATA[player_idx].rating_points - 1)
			G.BOXERS_DATA[next_idx].rating_points += 1
	
	_recalc_points()

func _recalc_points() -> void:
	if rating_indexes.is_empty():
		return
	
	if champion_index != -1:
		G.BOXERS_DATA[champion_index].rating_points = 100 + CHAMPION_BONUS
	
	var points: int = 98
	for i in range(rating_indexes.size()):
		var idx: int = rating_indexes[i]
		if idx == champion_index:
			continue
		G.BOXERS_DATA[idx].rating_points = points
		points -= 1
		if points < 1:
			points = 1

func reset() -> void:
	rating_indexes.clear()
	player_index = -1
	champion_index = -1
	player_boxer_id = ""
