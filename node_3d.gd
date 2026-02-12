extends Node3D
@onready var camera = $Camera3D

@onready var board = [
	["rook_white","white_knight","bishup_white","white_queen","white_king","bishup_white_2","white_knight_2","rook_white_2"],
	["pawn_white_1","pawn_white_2","pawn_white_3","pawn_white_4","pawn_white_5","pawn_white_6","pawn_white_7","pawn_white_8"],
	["blank","blank","blank","blank","blank","blank","blank","blank"],
	["blank","blank","blank","blank","blank","blank","blank","blank"],
	["blank","blank","blank","blank","blank","blank","blank","blank"],
	["blank","blank","blank","blank","blank","blank","blank","blank"],
	["pawn_black_1","pawn_black_2","pawn_black_3","pawn_black_4","pawn_black_5","pawn_black_6","pawn_black_7","pawn_black_8"],
	["rook_black","black_knight","black_bishup","black_queen","black_king","black_bishup_2","black_knight_2","rook_black_2"]
]
var target_color=[]
var total_target=0;
var target_index=0;


var board_copy = [[]]
var board_copy_check = [[]]

var index_of_selected = [4, 3]
var second_index_of_selected = [4, 3]
var selected_peice = "blank"
var second_selected_peice = "blank"
var sel_box_node
var done = true
var turn = "white"
var move_done = false
var color

var tuka=false
var king_color=null

var king_square

func check_the_mate():
	var board_mate = []
	for i in range(8): board_mate.append(board[i].duplicate())
	
	var target_found = false
	var attacker_color = "black" if turn == "white" else "white"
	
	# 1. Is the king currently in check?
	var king_in_check = check_the_check(attacker_color)

	# 2. Loop through all pieces of the current turn
	for i in range(8):
		for j in range(8):
			if turn in board_mate[i][j]:
				# RESET global board to clean state for this piece
				for r in range(8): board[r] = board_mate[r].duplicate()
				
				var piece = board[i][j]
				# Generate moves (this fills board with 'moveable'/'target')
				if "bishup" in piece: _bishup([i,j], piece, board)
				elif "rook" in piece: rook([i,j], piece, board)
				elif "pawn" in piece: _pawn([i,j], piece, board)
				elif "knight" in piece: knight([i,j], piece, board)
				elif "queen" in piece: 
					rook([i,j], piece, board)
					_bishup([i,j], piece, board)
				elif "king" in piece: _king([i,j], piece, board)
				
				# Remove moves that lead to/stay in check
				is_the_move_valid(piece, [i, j])

				# CHECK: Did any valid move survive?
				for r in range(8):
					for c in range(8):
						if board[r][c] == "target" or board[r][c] == "moveable":
							target_found = true
							print("route found at ",r ,c ,"by ", piece)
							
							break
						
					if target_found: break
			if target_found: break
		if target_found: break

	# 3. Final Decision
	if target_found:
		print("Result: NOT A MATE (Legal moves exist)")
	elif king_in_check:
		print("Result: CHECKMATE")
	else:
		print("Result: STALEMATE (Draw)")

	# Restore the board to how it was before the check
	for i in range(8): board[i] = board_mate[i].duplicate()
	
func make_box_different():
	for i in range(8):
		for j in  range(8):
			var sel_container = str(i + 1) + "_row"
			var csb = get_node(sel_container + "/" + str(i) + str(j) + "/" + str(i) + str(j))
			if csb.material:
				csb.material = csb.material.duplicate()
			else:
				# Create a NEW material
				var mat := StandardMaterial3D.new()
				mat.albedo_color = Color(1, 1, 1, 1) # base color
				csb.material = mat

func make_the_copy():
	board_copy = []
	for i in range(8):
		var row_copy = []
		for j in range(8):
			row_copy.append(board[i][j])
		board_copy.append(row_copy)


func make_the_copy_check():
	board_copy_check = []
	for i in range(8):
		var row_copy = []
		for j in range(8):
			row_copy.append(board[i][j])
		board_copy_check.append(row_copy)

func color_king(king_row, king_col):
	var container = str(king_row + 1) + "_row"
	var box_node = get_node(container + "/" + str(king_row) + str(king_col) + "/" + str(king_row) + str(king_col))
	if king_color != null:
		print("running the color back to normal")
		box_node.material.albedo_color = king_color
		king_color = null
	print("current color",box_node.material.albedo_color)
	print("previus color",king_color)

	

	# IF king is in check
	
func check_the_check(attacker_color: String) -> bool:

	var victim_color = "white" if attacker_color == "black" else "black"
	
	# 2. Iterate through every square to find attacker pieces
	for i in range(8):
		for j in range(8):
			var piece: String = board[i][j]
			
			# Only process if the piece belongs to the attacker
			if piece != "blank" and attacker_color in piece:
				
				# --- THE FIX: Create a FRESH copy for every single piece ---
				var move_test_board = []
				for row_idx in range(8):
					move_test_board.append(board[row_idx].duplicate())
				
				# 3. Generate moves for THIS piece on the FRESH copy
				var from = [i, j]
				if "bishup" in piece:
					_bishup(from, piece, move_test_board)
				elif "rook" in piece:
					rook(from, piece, move_test_board)
				elif "pawn" in piece:
					_pawn(from, piece, move_test_board)
				elif "knight" in piece:
					knight(from, piece, move_test_board)
				elif "queen" in piece:
					rook(from, piece, move_test_board)
					_bishup(from, piece, move_test_board)
				elif "king" in piece:
					_king(from, piece, move_test_board)

				# 4. Check if the victim's King was overwritten on this specific board
				var king_found = false
				for r in range(8):
					for c in range(8):
						if "king" in move_test_board[r][c] and victim_color in move_test_board[r][c]:
							king_found = true
							break
					if king_found: break
				
				# If the king is missing, it means this piece can capture it
				if not king_found:
					return true # Check detected!

	return false # No piece can hit the king
	

func is_the_move_valid(selected_peice: String,index_of_selected) -> void:

	var attacker_color = ""
	if turn == "white":
		attacker_color = "black"
	else:
		attacker_color = "white"


	var from_row: int = index_of_selected[0]
	var from_col: int = index_of_selected[1]

	for r in range(8):
		for c in range(8):
			var cell = board[r][c]
			if cell != "moveable" and cell != "target":
				continue

			# -------- simulate this move on a TEMP BOARD ----------
			var temp_board: Array = []
			for i in range(8):
				# copy from board_copy so no markers
				temp_board.append(board_copy[i].duplicate())

			# apply move: from -> to
			temp_board[from_row][from_col] = "blank"
			temp_board[r][c] = selected_peice

			# save old global board
			var old_board: Array = board
			# temporarily set global board to temp_board for check_the_check
			board = temp_board
			var illegal := check_the_check(attacker_color)
			# restore global board
			board = old_board

			# if the move leaves our own king in check -> remove marker
			if illegal:
				board[r][c] = board_copy[r][c]    # revert to original (piece / blank)
			else:
				# safe move → keep as "moveable"/"target"
				pass



func _king(index_of_selected_fun, selected_peice_fun,board):
	# down left 
	if (index_of_selected_fun[0] + 1 < 8 and index_of_selected_fun[1] - 1 >= 0):
		if board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] - 1] != "blank":
			if "white" in board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] - 1] and "black" in selected_peice_fun:
				board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] - 1] = "target"
			elif "black" in board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] - 1] and "white" in selected_peice_fun:
				board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] - 1] = "target"
		else:
			board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] - 1] = "moveable"
			
	# up left
	if (index_of_selected_fun[0] - 1 >= 0 and index_of_selected_fun[1] - 1 >= 0):
		if board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] - 1] != "blank":
			if "white" in board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] - 1] and "black" in selected_peice_fun:
				board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] - 1] = "target"
			elif "black" in board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] - 1] and "white" in selected_peice_fun:
				board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] - 1] = "target"
		else:
			board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] - 1] = "moveable"

	# down right
	if (index_of_selected_fun[0] + 1 < 8 and index_of_selected_fun[1] + 1 < 8):
		if board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] + 1] != "blank":
			if "white" in board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] + 1] and "black" in selected_peice_fun:
				board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] + 1] = "target"
			elif "black" in board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] + 1] and "white" in selected_peice_fun:
				board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] + 1] = "target"
		else:
			board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] + 1] = "moveable"

	# up right
	if (index_of_selected_fun[0] - 1 >= 0 and index_of_selected_fun[1] + 1 < 8):
		if board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] + 1] != "blank":
			if "white" in board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] + 1] and "black" in selected_peice_fun:
				board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] + 1] = "target"
			elif "black" in board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] + 1] and "white" in selected_peice_fun:
				board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] + 1] = "target"
		else:
			board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] + 1] = "moveable"

	# right
	if (index_of_selected_fun[1] + 1 < 8):
		if board[index_of_selected_fun[0]][index_of_selected_fun[1] + 1] != "blank":
			if "white" in board[index_of_selected_fun[0]][index_of_selected_fun[1] + 1] and "black" in selected_peice_fun:
				board[index_of_selected_fun[0]][index_of_selected_fun[1] + 1] = "target"
			elif "black" in board[index_of_selected_fun[0]][index_of_selected_fun[1] + 1] and "white" in selected_peice_fun:
				board[index_of_selected_fun[0]][index_of_selected_fun[1] + 1] = "target"
		else:
			board[index_of_selected_fun[0]][index_of_selected_fun[1] + 1] = "moveable"

	# left
	if (index_of_selected_fun[1] - 1 >= 0):
		if board[index_of_selected_fun[0]][index_of_selected_fun[1] - 1] != "blank":
			if "white" in board[index_of_selected_fun[0]][index_of_selected_fun[1] - 1] and "black" in selected_peice_fun:
				board[index_of_selected_fun[0]][index_of_selected_fun[1] - 1] = "target"
			elif "black" in board[index_of_selected_fun[0]][index_of_selected_fun[1] - 1] and "white" in selected_peice_fun:
				board[index_of_selected_fun[0]][index_of_selected_fun[1] - 1] = "target"
		else:
			board[index_of_selected_fun[0]][index_of_selected_fun[1] - 1] = "moveable"

	# down
	if (index_of_selected_fun[0] + 1 < 8):
		if board[index_of_selected_fun[0] + 1][index_of_selected_fun[1]] != "blank":
			if "black" in board[index_of_selected_fun[0] + 1][index_of_selected_fun[1]] and "white" in selected_peice_fun:
				board[index_of_selected_fun[0] + 1][index_of_selected_fun[1]] = "target"
			elif "white" in board[index_of_selected_fun[0] + 1][index_of_selected_fun[1]] and "black" in selected_peice_fun:
				board[index_of_selected_fun[0] + 1][index_of_selected_fun[1]] = "target"
		else:
			board[index_of_selected_fun[0] + 1][index_of_selected_fun[1]] = "moveable"

	# up
	if (index_of_selected_fun[0] - 1 >= 0):
		if board[index_of_selected_fun[0] - 1][index_of_selected_fun[1]] != "blank":
			if "white" in board[index_of_selected_fun[0] - 1][index_of_selected_fun[1]] and "black" in selected_peice_fun:
				board[index_of_selected_fun[0] - 1][index_of_selected_fun[1]] = "target"
			elif "black" in board[index_of_selected_fun[0] - 1][index_of_selected_fun[1]] and "white" in selected_peice_fun:
				board[index_of_selected_fun[0] - 1][index_of_selected_fun[1]] = "target"
		else:
			board[index_of_selected_fun[0] - 1][index_of_selected_fun[1]] = "moveable"


func _pawn(index_of_selected_fun, selected_peice_fun,board):
	if index_of_selected_fun[0] - 1 >= 0 and "black" in selected_peice_fun:
		if board[index_of_selected_fun[0] - 1][index_of_selected_fun[1]] == "blank":
			board[index_of_selected_fun[0] - 1][index_of_selected_fun[1]] = "moveable"
		if index_of_selected_fun[1] + 1 < 8:
			if "white" in board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] + 1]:
				board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] + 1] = "target"
		if index_of_selected_fun[1] - 1 >= 0:
			if "white" in board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] - 1]:
				board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] - 1] = "target"
		if index_of_selected_fun[0] == 6:
			if (board[index_of_selected_fun[0] - 1][index_of_selected_fun[1]] == "blank" or board[index_of_selected_fun[0] - 1][index_of_selected_fun[1]] == "moveable") and (board[index_of_selected_fun[0] - 2][index_of_selected_fun[1]] == "blank"):
				board[index_of_selected_fun[0] - 2][index_of_selected_fun[1]] = "moveable"

	if index_of_selected_fun[0] + 1 < 8 and "white" in selected_peice_fun:
		if board[index_of_selected_fun[0] + 1][index_of_selected_fun[1]] == "blank":
			board[index_of_selected_fun[0] + 1][index_of_selected_fun[1]] = "moveable"
		if index_of_selected_fun[1] + 1 < 8:
			if "black" in board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] + 1]:
				board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] + 1] = "target"
		if index_of_selected_fun[1] - 1 >= 0:
			if "black" in board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] - 1]:
				board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] - 1] = "target"
		if index_of_selected_fun[0] == 1:
			if board[index_of_selected_fun[0] + 2][index_of_selected_fun[1]] == "blank" and (board[index_of_selected_fun[0] + 1][index_of_selected_fun[1]] == "blank" or board[index_of_selected_fun[0] + 1][index_of_selected_fun[1]] == "moveable"):
				board[index_of_selected_fun[0] + 2][index_of_selected_fun[1]] = "moveable"


func _bishup(index_of_selected_fun, selected_peice_fun,board):
	for i in range(1, 8):
		if (index_of_selected_fun[0] + i < 8 and index_of_selected_fun[1] - i >= 0):
			if board[index_of_selected_fun[0] + i][index_of_selected_fun[1] - i] != "blank":
				if "white" in board[index_of_selected_fun[0] + i][index_of_selected_fun[1] - i] and "black" in selected_peice_fun:
					board[index_of_selected_fun[0] + i][index_of_selected_fun[1] - i] = "target"
				elif "black" in board[index_of_selected_fun[0] + i][index_of_selected_fun[1] - i] and "white" in selected_peice_fun:
					board[index_of_selected_fun[0] + i][index_of_selected_fun[1] - i] = "target"
				break
			else:
				board[index_of_selected_fun[0] + i][index_of_selected_fun[1] - i] = "moveable"

	for i in range(1, 8):
		if (index_of_selected_fun[0] - i >= 0 and index_of_selected_fun[1] - i >= 0):
			if board[index_of_selected_fun[0] - i][index_of_selected_fun[1] - i] != "blank":
				if "white" in board[index_of_selected_fun[0] - i][index_of_selected_fun[1] - i] and "black" in selected_peice_fun:
					board[index_of_selected_fun[0] - i][index_of_selected_fun[1] - i] = "target"
				elif "black" in board[index_of_selected_fun[0] - i][index_of_selected_fun[1] - i] and "white" in selected_peice_fun:
					board[index_of_selected_fun[0] - i][index_of_selected_fun[1] - i] = "target"
				break
			else:
				board[index_of_selected_fun[0] - i][index_of_selected_fun[1] - i] = "moveable"

	for i in range(1, 8):
		if (index_of_selected_fun[0] + i < 8 and index_of_selected_fun[1] + i < 8):
			if board[index_of_selected_fun[0] + i][index_of_selected_fun[1] + i] != "blank":
				if "white" in board[index_of_selected_fun[0] + i][index_of_selected_fun[1] + i] and "black" in selected_peice_fun:
					board[index_of_selected_fun[0] + i][index_of_selected_fun[1] + i] = "target"
				elif "black" in board[index_of_selected_fun[0] + i][index_of_selected_fun[1] + i] and "white" in selected_peice_fun:
					board[index_of_selected_fun[0] + i][index_of_selected_fun[1] + i] = "target"
				break
			else:
				board[index_of_selected_fun[0] + i][index_of_selected_fun[1] + i] = "moveable"

	for i in range(1, 8):
		if (index_of_selected_fun[0] - i >= 0 and index_of_selected_fun[1] + i < 8):
			if board[index_of_selected_fun[0] - i][index_of_selected_fun[1] + i] != "blank":
				if "white" in board[index_of_selected_fun[0] - i][index_of_selected_fun[1] + i] and "black" in selected_peice_fun:
					board[index_of_selected_fun[0] - i][index_of_selected_fun[1] + i] = "target"
				elif "black" in board[index_of_selected_fun[0] - i][index_of_selected_fun[1] + i] and "white" in selected_peice_fun:
					board[index_of_selected_fun[0] - i][index_of_selected_fun[1] + i] = "target"
				break
			else:
				board[index_of_selected_fun[0] - i][index_of_selected_fun[1] + i] = "moveable"


func visible():
	for i in range(8):
		for j in range(8):
			if board[i][j] == "moveable" :
				var container = str(i + 1) + "_row"
				var box_node = get_node(container + "/" + str(i) + str(j) + "/" + str(i) + str(j))
				box_node.visible = false
			if board[i][j]=="target":
				
				var sel_container = str(i+1) + "_row"
				var target_node = get_node(sel_container + "/" + str(i) + str(j) + "/" + str(i) + str(j))
				total_target+=1
				target_color.append(target_node.material.albedo_color)
				
				target_node.material.albedo_color=Color("#E53935")


func not_visible():
	for i in range(8):
		for j in range(8):
			var container = str(i + 1) + "_row"
			var box_node = get_node(container + "/" + str(i) + str(j) + "/" + str(i) + str(j))
			box_node.visible = true
			if board[i][j]=="target" and total_target>0:
				
				var sel_container = str(i+1) + "_row"
				var target_node = get_node(sel_container + "/" + str(i) + str(j) + "/" + str(i) + str(j))
				
				print("not_visible",target_color)
				target_node.material.albedo_color=target_color[target_index]
				target_index+=1
				total_target-=1
	target_color=[]
	total_target=0
	target_index=0


func rook(index_of_selected_fun, selected_peice_fun,board):
	for i in range(1, 8):
		if (index_of_selected_fun[1] + i < 8):
			if board[index_of_selected_fun[0]][index_of_selected_fun[1] + i] != "blank":
				if "white" in board[index_of_selected_fun[0]][index_of_selected_fun[1] + i] and "black" in selected_peice_fun:
					board[index_of_selected_fun[0]][index_of_selected_fun[1] + i] = "target"
				elif "black" in board[index_of_selected_fun[0]][index_of_selected_fun[1] + i] and "white" in selected_peice_fun:
					board[index_of_selected_fun[0]][index_of_selected_fun[1] + i] = "target"
				break
			else:
				board[index_of_selected_fun[0]][index_of_selected_fun[1] + i] = "moveable"

	for i in range(1, 8):
		if (index_of_selected_fun[1] - i >= 0):
			if board[index_of_selected_fun[0]][index_of_selected_fun[1] - i] != "blank":
				if "white" in board[index_of_selected_fun[0]][index_of_selected_fun[1] - i] and "black" in selected_peice_fun:
					board[index_of_selected_fun[0]][index_of_selected_fun[1] - i] = "target"
				elif "black" in board[index_of_selected_fun[0]][index_of_selected_fun[1] - i] and "white" in selected_peice_fun:
					board[index_of_selected_fun[0]][index_of_selected_fun[1] - i] = "target"
				break
			else:
				board[index_of_selected_fun[0]][index_of_selected_fun[1] - i] = "moveable"

	for i in range(1, 8):
		if (index_of_selected_fun[0] + i < 8):
			if board[index_of_selected_fun[0] + i][index_of_selected_fun[1]] != "blank":
				if "black" in board[index_of_selected_fun[0] + i][index_of_selected_fun[1]] and "white" in selected_peice_fun:
					board[index_of_selected_fun[0] + i][index_of_selected_fun[1]] = "target"
				elif "white" in board[index_of_selected_fun[0] + i][index_of_selected_fun[1]] and "black" in selected_peice_fun:
					board[index_of_selected_fun[0] + i][index_of_selected_fun[1]] = "target"
				break
			else:
				board[index_of_selected_fun[0] + i][index_of_selected_fun[1]] = "moveable"

	for i in range(1, 8):
		if (index_of_selected_fun[0] - i >= 0):
			if board[index_of_selected_fun[0] - i][index_of_selected_fun[1]] != "blank":
				if "white" in board[index_of_selected_fun[0] - i][index_of_selected_fun[1]] and "black" in selected_peice_fun:
					board[index_of_selected_fun[0] - i][index_of_selected_fun[1]] = "target"
				elif "black" in board[index_of_selected_fun[0] - i][index_of_selected_fun[1]] and "white" in selected_peice_fun:
					board[index_of_selected_fun[0] - i][index_of_selected_fun[1]] = "target"
				break
			else:
				board[index_of_selected_fun[0] - i][index_of_selected_fun[1]] = "moveable"


func knight(index_of_selected_fun, selected_peice_fun,board):
	if (index_of_selected_fun[0] + 2 < 8 and index_of_selected_fun[1] - 1 >= 0):
		if (board[index_of_selected_fun[0] + 2][index_of_selected_fun[1] - 1] == "blank"):
			board[index_of_selected_fun[0] + 2][index_of_selected_fun[1] - 1] = "moveable"
		elif ("white" in board[index_of_selected_fun[0] + 2][index_of_selected_fun[1] - 1]) and "black" in selected_peice_fun:
			board[index_of_selected_fun[0] + 2][index_of_selected_fun[1] - 1] = "target"
		elif ("black" in board[index_of_selected_fun[0] + 2][index_of_selected_fun[1] - 1]) and "white" in selected_peice_fun:
			board[index_of_selected_fun[0] + 2][index_of_selected_fun[1] - 1] = "target"

	if (index_of_selected_fun[0] + 2 < 8 and index_of_selected_fun[1] + 1 < 8):
		if (board[index_of_selected_fun[0] + 2][index_of_selected_fun[1] + 1] == "blank"):
			board[index_of_selected_fun[0] + 2][index_of_selected_fun[1] + 1] = "moveable"
		elif ("white" in board[index_of_selected_fun[0] + 2][index_of_selected_fun[1] + 1]) and "black" in selected_peice_fun:
			board[index_of_selected_fun[0] + 2][index_of_selected_fun[1] + 1] = "target"
		elif ("black" in board[index_of_selected_fun[0] + 2][index_of_selected_fun[1] + 1]) and "white" in selected_peice_fun:
			board[index_of_selected_fun[0] + 2][index_of_selected_fun[1] + 1] = "target"

	if (index_of_selected_fun[0] - 2 >= 0 and index_of_selected_fun[1] - 1 >= 0):
		if (board[index_of_selected_fun[0] - 2][index_of_selected_fun[1] - 1] == "blank"):
			board[index_of_selected_fun[0] - 2][index_of_selected_fun[1] - 1] = "moveable"
		elif ("white" in board[index_of_selected_fun[0] - 2][index_of_selected_fun[1] - 1]) and "black" in selected_peice_fun:
			board[index_of_selected_fun[0] - 2][index_of_selected_fun[1] - 1] = "target"
		elif ("black" in board[index_of_selected_fun[0] - 2][index_of_selected_fun[1] - 1]) and "white" in selected_peice_fun:
			board[index_of_selected_fun[0] - 2][index_of_selected_fun[1] - 1] = "target"

	if (index_of_selected_fun[0] - 2 >= 0 and index_of_selected_fun[1] + 1 < 8):
		if (board[index_of_selected_fun[0] - 2][index_of_selected_fun[1] + 1] == "blank"):
			board[index_of_selected_fun[0] - 2][index_of_selected_fun[1] + 1] = "moveable"
		elif ("white" in board[index_of_selected_fun[0] - 2][index_of_selected_fun[1] + 1]) and "black" in selected_peice_fun:
			board[index_of_selected_fun[0] - 2][index_of_selected_fun[1] + 1] = "target"
		elif ("black" in board[index_of_selected_fun[0] - 2][index_of_selected_fun[1] + 1]) and "white" in selected_peice_fun:
			board[index_of_selected_fun[0] - 2][index_of_selected_fun[1] + 1] = "target"

	if (index_of_selected_fun[0] + 1 < 8 and index_of_selected_fun[1] + 2 < 8):
		if (board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] + 2] == "blank"):
			board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] + 2] = "moveable"
		elif ("white" in board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] + 2]) and "black" in selected_peice_fun:
			board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] + 2] = "target"
		elif ("black" in board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] + 2]) and "white" in selected_peice_fun:
			board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] + 2] = "target"

	if (index_of_selected_fun[0] - 1 >= 0 and index_of_selected_fun[1] + 2 < 8):
		if (board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] + 2] == "blank"):
			board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] + 2] = "moveable"
		elif ("white" in board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] + 2]) and "black" in selected_peice_fun:
			board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] + 2] = "target"
		elif ("black" in board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] + 2]) and "white" in selected_peice_fun:
			board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] + 2] = "target"
		
	if (index_of_selected_fun[0] - 1 >= 0 and index_of_selected_fun[1] - 2 >= 0):
		if (board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] - 2] == "blank"):
			board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] - 2] = "moveable"
		elif ("white" in board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] - 2]) and "black" in selected_peice_fun:
			board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] - 2] = "target"
		elif ("black" in board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] - 2]) and "white" in selected_peice_fun:
			board[index_of_selected_fun[0] - 1][index_of_selected_fun[1] - 2] = "target"

	if (index_of_selected_fun[0] + 1 < 8 and index_of_selected_fun[1] - 2 >= 0):
		if (board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] - 2] == "blank"):
			board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] - 2] = "moveable"
		elif ("white" in board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] - 2]) and "black" in selected_peice_fun:
			board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] - 2] = "target"
		elif ("black" in board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] - 2]) and "white" in selected_peice_fun:
			board[index_of_selected_fun[0] + 1][index_of_selected_fun[1] - 2] = "target"


 
func _ready() -> void:
	make_the_copy()
	make_the_copy_check()
	make_box_different()


func _input(event):
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_A:
			for k in range(8):
				var row_text = ""
				for l in range(8):
					row_text += str(board[k][l]) + " "
				print(row_text)


func _process(delta: float) -> void:
	
	if selected_peice != "blank":
		if camera.selected != "blank":
			second_selected_peice = str(camera.selected).strip_edges()
			if second_selected_peice.is_valid_int():
				var row = int(second_selected_peice[0])
				var col = int(second_selected_peice[1])
				second_index_of_selected = [row, col]
				second_selected_peice = board[row][col]

				print("Second selected piece:", second_selected_peice)
				print("Second index:", second_index_of_selected)
				
				if second_selected_peice == "target" or second_selected_peice == "moveable":
					not_visible()
					move_done = true
					
					board[index_of_selected[0]][index_of_selected[1]] = "blank"
					board[second_index_of_selected[0]][second_index_of_selected[1]] = selected_peice
					
					var container = str(second_index_of_selected[0] + 1) + "_row"
					var box_node = get_node(container + "/" + str(second_index_of_selected[0]) + str(second_index_of_selected[1]) + "/" + str(second_index_of_selected[0]) + str(second_index_of_selected[1]))
					var peice = get_node(selected_peice)
					
					peice.global_transform.origin = box_node.global_transform.origin


			else:
				for i in range(8):
					for j in range(8):
						if second_selected_peice == board_copy[i][j]:
							second_index_of_selected = [i, j]
							break
				if board[second_index_of_selected[0]][second_index_of_selected[1]] == "target" or second_selected_peice == "moveable":
					not_visible()
					move_done = true
					
					board[index_of_selected[0]][index_of_selected[1]] = "blank"
					board[second_index_of_selected[0]][second_index_of_selected[1]] = selected_peice
					
					var container2 = str(second_index_of_selected[0] + 1) + "_row"
					var box_node2 = get_node(container2 + "/" + str(second_index_of_selected[0]) + str(second_index_of_selected[1]) + "/" + str(second_index_of_selected[0]) + str(second_index_of_selected[1]))
					var peice2 = get_node(selected_peice)
					
					peice2.global_transform.origin = box_node2.global_transform.origin
					
			# clear highlights
			not_visible()
			for i in range(8):
				for j in range(8):
					if board[i][j] == "moveable":
						board[i][j] = "blank"
					if board[i][j] == "target":
						board[i][j] = board_copy[i][j]

			# remove captured piece nodes
			for i in range(8):
				for j in range(8):
					var piece_exists = false
					for r in range(8):
						if board_copy[i][j] in board[r]:
							piece_exists = true
							break
					if not piece_exists and board_copy[i][j] != "blank":
						if has_node(board_copy[i][j]):
							get_node(board_copy[i][j]).queue_free()
							
			camera.selected = "blank"
			selected_peice = "blank"
			sel_box_node.material.albedo_color=color
			second_selected_peice = "blank"

	# -------- first click (select piece) --------
	if selected_peice == "blank":
		if camera.selected != "blank":
			selected_peice = str(camera.selected).strip_edges()

			if selected_peice.is_valid_int():
				
				
				var row = int(selected_peice[0])
				var col = int(selected_peice[1])
				index_of_selected = [row, col]
				selected_peice = board[row][col]

				print("Selected piece:", selected_peice)
				print("Index:", index_of_selected)
				if turn in selected_peice:
					var sel_container = str(index_of_selected[0] + 1) + "_row"
					sel_box_node = get_node(sel_container + "/" + str(index_of_selected[0]) + str(index_of_selected[1]) + "/" + str(index_of_selected[0]) + str(index_of_selected[1]))
					
					color=sel_box_node.material.albedo_color
					sel_box_node.material.albedo_color=Color("#4DA3FF")
					make_the_copy()
					if "bishup" in selected_peice:
						_bishup(index_of_selected, selected_peice,board)
						is_the_move_valid(selected_peice,index_of_selected)
						visible()
					elif "rook" in selected_peice:
						rook(index_of_selected, selected_peice,board)
						is_the_move_valid(selected_peice,index_of_selected)
						visible()
					elif "pawn" in selected_peice:
						_pawn(index_of_selected, selected_peice,board)
						is_the_move_valid(selected_peice,index_of_selected)
						visible()
					elif "knight" in selected_peice:
						knight(index_of_selected, selected_peice,board)
						is_the_move_valid(selected_peice,index_of_selected)
						visible()
					elif "queen" in selected_peice:
						rook(index_of_selected, selected_peice,board)
						_bishup(index_of_selected, selected_peice,board)
						is_the_move_valid(selected_peice,index_of_selected)
						visible()
					elif "king" in selected_peice:
						_king(index_of_selected, selected_peice,board)
						is_the_move_valid(selected_peice,index_of_selected)
						visible()
				else:
					selected_peice = "blank"
					
					
			else:
				
				for i in range(8):
					for j in range(8):
						if selected_peice == board[i][j]:
							index_of_selected = [i, j]
				if turn in selected_peice:
					var sel_container = str(index_of_selected[0] + 1) + "_row"
					sel_box_node = get_node(sel_container + "/" + str(index_of_selected[0]) + str(index_of_selected[1]) + "/" + str(index_of_selected[0]) + str(index_of_selected[1]))
					color=sel_box_node.material.albedo_color
					sel_box_node.material.albedo_color=Color("#4DA3FF")
					make_the_copy()
					if "bishup" in selected_peice:
						_bishup(index_of_selected, selected_peice,board)
						is_the_move_valid(selected_peice,index_of_selected)
						visible()
					elif "rook" in selected_peice:
						rook(index_of_selected, selected_peice,board)
						is_the_move_valid(selected_peice,index_of_selected)
						visible()
					elif "pawn" in selected_peice:
						_pawn(index_of_selected, selected_peice,board)
						is_the_move_valid(selected_peice,index_of_selected)
						visible()
					elif "knight" in selected_peice:
						knight(index_of_selected, selected_peice,board)
						is_the_move_valid(selected_peice,index_of_selected)
						visible()
					elif "queen" in selected_peice:
						rook(index_of_selected, selected_peice,board)
						_bishup(index_of_selected, selected_peice,board)
						is_the_move_valid(selected_peice,index_of_selected)
						visible()
					elif "king" in selected_peice:
						_king(index_of_selected, selected_peice,board)
						is_the_move_valid(selected_peice,index_of_selected)
						visible()
				else:
					selected_peice = "blank"
					

			camera.selected = "blank"



	if move_done: 
		make_the_copy()
		if turn == "white": 
			turn = "black" 
		else:
			turn = "white" 
		var attacker_color = "" 
		if turn == "white": 
			attacker_color = "black" 
		else:
			attacker_color = "white"
		
		if check_the_check(attacker_color): 
			print(turn, "king is in danger")
			var king_row=-1
			var king_col=-1
			for i in range(8):
				for j in range(8):
					if turn in board[i][j] and "king" in board[i][j]:
						king_row=i
						king_col=j
			var sel_container = str(king_row + 1) + "_row"
			var csb = get_node(sel_container + "/" + str(king_row) + str(king_col) + "/" + str(king_row) + str(king_col))
			if (csb.material.albedo_color==Color(0,0,0,1) or csb.material.albedo_color==Color(1,1,1,1) and tuka==false):
				king_color=csb.material.albedo_color
				king_square=csb
				csb.material.albedo_color=Color("#FF1744")
				print("changing the color to red")
				tuka=true
				
			
		else: 
			print(turn, "king is safeie") 
			
			if tuka:
				print("chnging to normal back again")
				print(king_color)
				print(turn)
				king_square.material.albedo_color=king_color
				tuka=false
		check_the_mate()
		move_done = false
