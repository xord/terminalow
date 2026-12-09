require 'fileutils'
require 'json'


module Terminalow
  # What the app keeps from a run to the next, in a file of JSON.
  #
  class Settings
    def self.path()
      dir = Xot.osx? ? '~/Library/Application Support' : ENV['XDG_CONFIG_HOME'] || '~/.config'
      File.expand_path 'Terminalow/settings.json', dir
    end

    def initialize(path = Settings.path)
      @path, @values = path, load(path)
    end

    # The frames of the window on the screens it was on, the last one it was
    # on last.
    #
    # @return [Hash] {name of the screen => [x, y, width, height]}
    #
    def frames()
      frames = @values['frames']
      return {} unless frames.is_a? Hash
      frames.select do |_, frame|
        (frame in [Numeric, Numeric, Numeric => w, Numeric => h]) && w > 0 && h > 0
      end
    end

    def set_frame(screen, frame)
      frames = self.frames
      frames.delete screen
      frames[screen]    = frame.to_a.map(&:round)
      @values['frames'] = frames
    end

    def font_size()
      size = @values['font_size']
      size if size.is_a?(Numeric) && size > 0
    end

    def font_size=(size)
      @values['font_size'] = size
    end

    # A file not to be written, as in a home not writable, is not what the
    # terminal is to die of.
    #
    def save()
      FileUtils.mkdir_p File.dirname(@path)
      # a file written half is not left to be read
      File.write "#{@path}.tmp", JSON.pretty_generate(@values) + "\n"
      File.rename "#{@path}.tmp", @path
    rescue SystemCallError => e
      warn "Terminalow: failed to save the settings: #{e.message}"
    end

    private

    # nothing of a file not there yet, or broken
    def load(path)
      values = JSON.parse File.read(path)
      values.is_a?(Hash) ? values : {}
    rescue SystemCallError, JSON::ParserError
      {}
    end
  end
end
