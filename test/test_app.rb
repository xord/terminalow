require 'test/unit'
require 'terminalow'

class TestApp < Test::Unit::TestCase
  App     = Terminalow::App
  SCREENS = {'Main' => [0, 0, 1000, 800], 'Side' => [1000, 0, 500, 400]}

  def frame_to_show(frames, screens = SCREENS)
    App.frame_to_show frames, screens
  end

  def test_frame_to_show()
    assert_equal App::FRAME,           frame_to_show({})
    assert_equal [10, 20, 300, 200],   frame_to_show({'Main' => [10, 20, 300, 200]})
    assert_equal [1100, 50, 300, 200], frame_to_show({'Side' => [1100, 50, 300, 200]})
  end

  def test_frame_to_show_on_the_screen_it_was_on_last()
    frames = {'Main' => [10, 20, 300, 200], 'Side' => [1100, 50, 320, 240]}
    assert_equal [1100, 50, 320, 240], frame_to_show(frames)
    assert_equal [10, 20, 300, 200],   frame_to_show(frames.to_a.reverse.to_h)
  end

  def test_frame_to_show_with_the_screen_taken_away()
    frames = {'Main' => [10, 20, 300, 200], 'Side' => [1100, 50, 320, 240]}
    assert_equal [10, 20, 300, 200], frame_to_show(frames, SCREENS.slice('Main'))

    x, y = App::FRAME[0, 2]
    assert_equal [x, y, 320, 240], frame_to_show(frames.slice('Side'), SCREENS.slice('Main'))
  end

  def test_frame_to_show_out_of_the_screen()
    x, y = App::FRAME[0, 2]
    assert_equal [x, y, 300, 200], frame_to_show({'Main' => [-290, 20, 300, 200]})
    assert_equal [x, y, 300, 200], frame_to_show({'Main' => [990, 20, 300, 200]})
    assert_equal [x, y, 300, 200], frame_to_show({'Main' => [10, -30, 300, 200]})
    assert_equal [x, y, 300, 200], frame_to_show({'Main' => [10, 790, 300, 200]})
    # the screen changed to a smaller one of the same name
    assert_equal [x, y, 300, 200], frame_to_show({'Main' => [1100, 50, 300, 200]})
  end
end
