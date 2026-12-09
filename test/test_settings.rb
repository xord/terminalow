require 'test/unit'
require 'tmpdir'
require 'terminalow'

class TestSettings < Test::Unit::TestCase
  def settings(&block)
    Dir.mktmpdir do |dir|
      block.call File.join(dir, 'Terminalow', 'settings.json')
    end
  end

  def write(path, content)
    FileUtils.mkdir_p File.dirname(path)
    File.write path, content
  end

  def test_empty()
    settings do |path|
      s = Terminalow::Settings.new path
      assert_equal({}, s.frames)
      assert_nil s.font_size
    end
  end

  def test_save()
    settings do |path|
      s           = Terminalow::Settings.new path
      s.font_size = 20.0
      s.set_frame 'A "B" Display', [10.4, 20.6, 300, 200]
      s.save

      s = Terminalow::Settings.new path
      assert_equal({'A "B" Display' => [10, 21, 300, 200]}, s.frames)
      assert_equal 20, s.font_size
      assert_false File.exist?("#{path}.tmp")
    end
  end

  def test_save_to_a_place_not_writable()
    settings do |path|
      File.write File.dirname(path), 'a file where the directory is to be'
      s           = Terminalow::Settings.new path
      s.font_size = 20
      assert_nothing_raised {capture_output {s.save}}
    end
  end

  def test_set_frame()
    settings do |path|
      s = Terminalow::Settings.new path
      s.set_frame 'Main', [1, 2, 3, 4]
      s.set_frame 'Side', [5, 6, 7, 8]
      assert_equal %w[Main Side], s.frames.keys

      # the screen the window is on last comes last
      s.set_frame 'Main', [9, 10, 11, 12]
      s.save
      frames = Terminalow::Settings.new(path).frames
      assert_equal %w[Side Main],   frames.keys
      assert_equal [9, 10, 11, 12], frames['Main']
    end
  end

  def test_load_broken_file()
    settings do |path|
      write path, '{"frames": {"Main": [1, 2'
      assert_equal({}, Terminalow::Settings.new(path).frames)

      write path, '[1, 2, 3]'
      assert_equal({}, Terminalow::Settings.new(path).frames)
    end
  end

  def test_load_wrong_values()
    settings do |path|
      write path, '{"frames": [1, 2, 3, 4], "font_size": "big"}'
      s = Terminalow::Settings.new path
      assert_equal({}, s.frames)
      assert_nil s.font_size

      write path, <<~JSON
        {"font_size": -1, "frames": {
          "Short": [1, 2, 3], "Empty": [1, 2, 0, 4], "Text": [1, "2", 3, 4], "Good": [1, 2, 3, 4]}}
      JSON
      s = Terminalow::Settings.new path
      assert_equal({'Good' => [1, 2, 3, 4]}, s.frames)
      assert_nil s.font_size
    end
  end
end
