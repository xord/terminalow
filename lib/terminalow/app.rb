module Terminalow
  class App
    FRAME   = [100, 100, 720, 450]

    # how much of a window has to be on its screen, to be caught and moved
    MARGIN  = 50

    # how far a new window is from the one it is made over
    CASCADE = 24

    # The frame to show the first window at: the one it had on the screen it
    # was on last, of the screens there are now, as a display may be taken
    # away, or changed. With none to show it on, only its size is taken.
    #
    # @param [Hash] frames  {name => [x, y, width, height]}, of Settings#frames
    # @param [Hash] screens {name => [x, y, width, height]} of the screens now
    #
    def self.frame_to_show(frames, screens)
      _, frame = frames.reverse_each.find do |name, (x, y, w, _)|
        sx, sy, sw, sh = screens[name]
        sx &&
          x + w > sx + MARGIN && x < sx + sw - MARGIN &&
          y     >= sy         && y < sy + sh - MARGIN
      end
      frame || [*FRAME[0, 2], *(frames.values.last || FRAME)[2, 2]]
    end

    def start()
      # the application, and its menu, are there only once it starts
      Reflex.start name: 'Terminalow' do |_|
        @settings = Settings.new
        add_menus
        new_window
      end
    end

    private

    def add_menus()
      menu = Reflex::Application.instance.menu || return

      # between the menus of the application and of the windows
      file = menu.add Reflex::Menu.new('File'), index: 1
      add_item(file, 'New Window',   %i[n command]) {new_window}
      add_item(file, 'Close Window', %i[w command]) {window&.close}

      edit = menu.add Reflex::Menu.new('Edit'), index: 2
      add_item(edit, 'Copy',  %i[c command], enabled: -> {window&.copyable?})  {window&.copy}
      add_item(edit, 'Paste', %i[v command], enabled: -> {window&.pasteable?}) {window&.paste}

      view = menu.add Reflex::Menu.new('View'), index: 3
      add_item(view, 'Bigger',      [:equal, :command]) {window&.bigger_font}
      add_item(view, 'Smaller',     [:minus, :command]) {window&.smaller_font}
      add_item(view, 'Actual Size', [:'0',   :command]) {window&.reset_font}
    end

    # @param [Array] shortcut the key and the modifiers, as [:c, :command]
    # @param [Proc]  enabled  tells if the item is enabled, when it is shown
    #
    def add_item(menu, label, shortcut, enabled: nil, &click)
      item = menu.add Reflex::Menu.new(label, shortcut: shortcut)
      item.after(:on_click) {|_| click.call}
      item.after(:on_show)  {|_| item.enable enabled.call} if enabled
    end

    # The window the menus are for.
    #
    def window()
      Reflex::Application.instance.windows.find(&:active?)
    end

    def new_window()
      Window.new(@settings, frame: next_frame, font_size: next_font_size, chdir: directory).show
    end

    def next_frame()
      front = window
      # the frame of the full screen is not one to make a window by
      if front && !front.fullscreen?
        x, y, w, h = front.frame.to_a
        return [x + CASCADE, y + CASCADE, w, h]
      end

      App.frame_to_show @settings.frames, Reflex::Screen.all.to_h {[_1.name, _1.frame.to_a]}
    end

    def next_font_size()
      window&.font_size || @settings.font_size || Window::FONT_SIZE
    end

    # The one of the terminal this is run from, but the home if it is not
    # from one, as the packaged app opened in Finder, which runs in its own
    # bundle.
    #
    def directory()
      $stdin.tty? ? nil : Dir.home
    end
  end
end
