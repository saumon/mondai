require "test_helper"

class ApplicationHelperTest < ActionView::TestCase
  test "kanji_numeral writes ranks in Japanese numerals" do
    {
      1 => "一", 9 => "九", 10 => "十", 11 => "十一", 20 => "二十",
      99 => "九十九", 100 => "百", 101 => "百一", 210 => "二百十", 999 => "九百九十九"
    }.each do |number, kanji|
      assert_equal kanji, kanji_numeral(number), "for #{number}"
    end
  end

  test "kanji_numeral keeps Arabic digits outside 1 to 999" do
    assert_equal "1000", kanji_numeral(1000)
    assert_equal "0", kanji_numeral(0)
  end
end
