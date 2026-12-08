module Terminalow
  class App
    FONT_SIZE = 18

    def start
      # the shell starts where this is run: in the directory of the terminal it
      # is run from, but in the home if it is not from one, as the packaged app
      # opened in Finder, which runs in its own bundle
      dir         = $stdin.tty? ? nil : Dir.home
      terminal    = Reflex::Terminal.new.spawn chdir: dir
      view        = Reflex::TerminalView.new terminal: terminal, font_size: FONT_SIZE
      app         = self
      shortcut    = Xot.osx? ? %i[command] : %i[control shift]
      taken       = []
      flash       = 0
      flash_timer = nil

      view.after :on_draw do |e|
        next if flash <= 0
        e.painter.fill 1, flash
        e.painter.rect e.bounds
      end

      view.before :on_key_down do |e|
        prefix  = shortcut.sort
        # the font is resized only on macos, by command: the keys held with
        # control tell no characters to find a '+' or a '-' of the layout by
        command = %i[command]
        # a '+' needs shift wherever the layout puts it
        shifted = %i[command shift]

        case [e.chars, e.code, e.modifiers.sort]
        in ['+' | '=', _,             ^command | ^shifted] then resize_font view,  2
        in ['-',       _,             ^command | ^shifted] then resize_font view, -2
        in [_, Reflex::KEY_NUM_PLUS,  ^command]            then resize_font view,  2
        in [_, Reflex::KEY_NUM_MINUS, ^command]            then resize_font view, -2
        in [_, Reflex::KEY_0,         ^command]            then view.font_size = FONT_SIZE
        in [_, Reflex::KEY_NUM_0,     ^command]            then view.font_size = FONT_SIZE
        in [_, Reflex::KEY_C,         ^prefix]             then copy  terminal unless e.repeat?
        in [_, Reflex::KEY_V,         ^prefix]             then paste terminal unless e.repeat?
        else next
        end

        # the press is taken, so its release has to be taken with it or the
        # child is told a key went up that it never saw go down. The modifier
        # can be let go first, so the key itself is what has to be remembered
        taken |= [e.code]
        :skip
      end

      view.before :on_key_up do |e|
        :skip if taken.delete e.code
      end

      # on the release, not the press: a native menu runs an event loop of its
      # own and swallows the mouse up, which would leave the window believing the
      # button was still down and every later drag starting where it was clicked
      view.before :on_pointer_up do |e|
        next unless e.right?
        m = Reflex::Menu.new

        # the blocks of on are run as methods of the menus, not of the app
        c = m.add Reflex::Menu.new('Copy')
        c.on(:show)  {|_| c.enable app.copyable?(terminal)}
        c.on(:click) {|_| app.copy terminal}

        p = m.add Reflex::Menu.new('Paste')
        p.on(:show)  {|_| p.enable app.pasteable?}
        p.on(:click) {|_| app.paste terminal}

        m.popup view, e.x, e.y
      end

      view.on :bell do |_|
        flash = 0.8

        flash_timer&.stop
        flash_timer = view.interval do
          flash *= 0.9
          flash  = 0 if flash < 0.01
          view.redraw
          flash_timer.stop if flash <= 0
        end
      end

      win = Reflex::Window.new do
        title "Terminalow #{Terminalow.version}"
        frame 100, 100, 720, 450
      end
      win.add view
      win.show

      Reflex.start
    end

    def copy(terminal)
      text = terminal.selected_text
      Reflex::Clipboard.text = text unless text.empty?
    end

    def copyable?(terminal)
      terminal.selection?
    end

    def paste(terminal)
      text = Reflex::Clipboard.text
      return if text.to_s.empty?
      terminal.scroll_to 0 if terminal.scroll != 0
      terminal.paste text
    end

    def pasteable?()
      !Reflex::Clipboard.text.to_s.empty?
    end

    def resize_font(view, step)
      view.font_size = (view.font_size + step).clamp 6..96
    end
  end
end
