extends GdUnitTestSuite
## The dark band behind words over the world (the UI plan's U1): it hugs the words with 5 px on
## each side, grows a line at a time, and lies in whole pixels.


func test_the_band_hugs_one_line_with_five_pixels_each_side() -> void:
	assert_int(TextBand.PAD).is_equal(5)
	var band: Rect2 = TextBand.rect_for(40.0, 1, 100.0, 20.0, 10.0)
	assert_that(band).is_equal(Rect2(75, 19, 50, 12))
	assert_float(band.get_center().x).override_failure_message("centred on the words").is_equal(100.0)


func test_the_band_grows_with_each_line() -> void:
	var one: Rect2 = TextBand.rect_for(40.0, 1, 100.0, 20.0, 10.0)
	var three: Rect2 = TextBand.rect_for(40.0, 3, 100.0, 20.0, 10.0)
	assert_float(three.size.y - one.size.y).is_equal(20.0)
	assert_float(three.position.y).override_failure_message("it grows downward, from the first line").is_equal(one.position.y)


func test_the_band_is_whole_pixels_and_never_narrower_than_the_words() -> void:
	for width: float in [40.4, 37.0, 81.6]:
		for centre: float in [100.3, 319.5, 320.0]:
			var band: Rect2 = TextBand.rect_for(width, 2, centre, 20.6, 9.5)
			for value: float in [band.position.x, band.position.y, band.size.x, band.size.y]:
				assert_float(value).override_failure_message("%s is whole pixels" % band).is_equal(floorf(value))
			assert_float(band.size.x).is_greater_equal(width + TextBand.PAD * 2)
			assert_float(band.position.x).is_less_equal(centre - width / 2.0 - TextBand.PAD + 1.0)
			assert_float(band.end.x).is_greater_equal(centre + width / 2.0 + TextBand.PAD - 1.0)


func test_words_from_a_left_edge() -> void:
	assert_that(TextBand.rect_from(30.0, 1, 50.0, 10.0, 10.0)).is_equal(Rect2(45, 9, 40, 12))


func test_no_words_no_band() -> void:
	assert_bool(TextBand.rect_for(0.0, 1, 100.0, 20.0, 10.0).has_area()).is_false()
	assert_bool(TextBand.rect_for(40.0, 0, 100.0, 20.0, 10.0).has_area()).is_false()
