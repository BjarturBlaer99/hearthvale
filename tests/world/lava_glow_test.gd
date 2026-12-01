extends GdUnitTestSuite
## The lava's glow (LavaGlow, pure; the lava cavern plan, step 1): one steady glow for each
## block of three by three cells that holds lava, at the middle of its lava, reaching further the
## more it holds, never more than the cap, and lighting no pool.


func test_one_glow_for_each_block_that_holds_lava() -> void:
	# Two cells in block (0, 0), one in block (1, 0), four in block (0, 1).
	var cells: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(4, 1), Vector2i(0, 3), Vector2i(1, 3), Vector2i(0, 4), Vector2i(1, 4)]
	var glows: Array = LavaGlow.glows(cells)
	assert_int(glows.size()).is_equal(3)
	# In the order of their blocks, by row then column.
	assert_that(glows[0]["at"]).override_failure_message("the middle of its lava").is_equal((GridBody.cell_center(Vector2i(0, 0)) + GridBody.cell_center(Vector2i(1, 0))) / 2.0)
	assert_that(glows[1]["at"]).is_equal(GridBody.cell_center(Vector2i(4, 1)))
	assert_that(glows[2]["at"]).is_equal(GridBody.cell_center(Vector2i(0, 3)) + Vector2(8, 8))
	assert_float(float(glows[0]["radius"])).is_equal(LavaGlow.radius_for(2))
	assert_float(float(glows[1]["radius"])).is_equal(LavaGlow.RADIUS)
	assert_float(float(glows[2]["radius"])).override_failure_message("more lava reaches further").is_greater(float(glows[0]["radius"]))
	for one: Dictionary in glows:
		assert_that(one["color"]).is_equal(LavaGlow.COLOR)
		assert_bool(one["flickers"]).override_failure_message("its glow is steady").is_false()
		assert_bool(one["at_dusk"]).override_failure_message("it shines at every hour").is_false()
		assert_bool(one["pool"]).override_failure_message("one engine light a block: no pool").is_false()


func test_the_same_cells_in_any_order_give_the_same_glows() -> void:
	var cells: Array[Vector2i] = [Vector2i(7, 2), Vector2i(2, 2), Vector2i(8, 8), Vector2i(2, 2)]
	var backwards: Array[Vector2i] = cells.duplicate()
	backwards.reverse()
	assert_array(LavaGlow.glows(backwards)).is_equal(LavaGlow.glows(cells))
	assert_float(float(LavaGlow.glows([Vector2i(2, 2), Vector2i(2, 2)] as Array[Vector2i])[0]["radius"])).override_failure_message("a cell counted once").is_equal(LavaGlow.RADIUS)


func test_never_more_than_the_cap_the_fullest_blocks_kept() -> void:
	var cells: Array[Vector2i] = []
	# Twenty blocks with one cell each, and one full block.
	for i: int in 20:
		cells.append(Vector2i(i * 3, 30))
	for y: int in 3:
		for x: int in 3:
			cells.append(Vector2i(x, y))
	var glows: Array = LavaGlow.glows(cells)
	assert_int(glows.size()).is_equal(LavaGlow.MOST)
	assert_float(float(glows[0]["radius"])).override_failure_message("the full block is kept").is_equal(LavaGlow.radius_for(9))
	assert_int(LavaGlow.glows(cells, 4).size()).is_equal(4)
	assert_int(LavaGlow.MOST).override_failure_message("with the hero's own pool, under the engine's cap").is_less(AreaLighting.MAX_LIGHTS)
	assert_array(LavaGlow.glows([] as Array[Vector2i])).is_empty()
