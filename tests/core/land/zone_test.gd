extends GdUnitTestSuite
## Zone (the wasteland pivot, N6): the cells of one map where the ground can be changed, a mask
## laid as rows of text.


func test_rows_of_text_lay_the_zone() -> void:
	var zone: Zone = Zone.from_rows(PackedStringArray(["..##.", ".#...", "....."]))
	assert_bool(zone.is_empty()).is_false()
	assert_int(zone.count()).is_equal(3)
	assert_that(zone.size()).is_equal(Vector2i(5, 3))
	assert_bool(zone.has(Vector2i(2, 0))).is_true()
	assert_bool(zone.has(Vector2i(3, 0))).is_true()
	assert_bool(zone.has(Vector2i(1, 1))).is_true()
	assert_bool(zone.has(Vector2i(0, 2))).override_failure_message("x and y are not swapped").is_false()
	assert_bool(zone.has(Vector2i(1, 0))).is_false()
	assert_bool(zone.has(Vector2i(-1, 0))).is_false()
	assert_bool(zone.has(Vector2i(2, 9))).is_false()
	assert_array(zone.cells()).override_failure_message("row by row").is_equal([Vector2i(2, 0), Vector2i(3, 0), Vector2i(1, 1)])


func test_only_the_zone_letter_is_a_zone_cell() -> void:
	var zone: Zone = Zone.from_rows(PackedStringArray(["#w.b r#"]))
	assert_int(zone.count()).is_equal(2)
	assert_array(zone.cells()).is_equal([Vector2i(0, 0), Vector2i(6, 0)])
	assert_str(Zone.IN).is_equal("#")
	assert_str(Zone.OUT).is_equal(".")


func test_a_map_with_no_rows_has_no_zone() -> void:
	var none: Zone = Zone.from_rows(PackedStringArray())
	assert_bool(none.is_empty()).is_true()
	assert_int(none.count()).is_equal(0)
	assert_bool(none.has(Vector2i.ZERO)).is_false()
	assert_bool(Zone.new().is_empty()).is_true()
	assert_bool(Zone.from_rows(PackedStringArray(["....", "...."])).is_empty()).is_true()


func test_cells_go_to_rows_and_back() -> void:
	var cells: Array[Vector2i] = [Vector2i(0, 0), Vector2i(3, 1), Vector2i(1, 2)]
	var rows: PackedStringArray = Zone.rows_of(cells, Vector2i(4, 3))
	assert_array(Array(rows)).is_equal(["#...", "...#", ".#.."])
	var zone: Zone = Zone.from_rows(rows)
	assert_array(zone.cells()).is_equal([Vector2i(0, 0), Vector2i(3, 1), Vector2i(1, 2)])
	assert_that(zone.size()).is_equal(Vector2i(4, 3))
