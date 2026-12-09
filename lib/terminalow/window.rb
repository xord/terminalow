module Terminalow
  # A window of a terminal, with a shell of its own.
  #
  class Window < Reflex::Window
    FONT_SIZE     = 18
    FONT_SIZES    = 6..96
    FONT_STEP     = 2

    COMMAND       = %i[command]
    COMMAND_SHIFT = %i[command shift]
    # ctrl+c is the interrupt, so everywhere but macos takes shift as well
    SHORTCUT      = Xot.osx? ? COMMAND : %i[control shift]

    # @param [Settings] settings to keep the frame and the size of the font in
    # @param [String]   chdir    the directory the shell starts in
    #
    def initialize(settings, frame:, font_size:, chdir: nil)
      super title: "Terminalow #{Terminalow.version}"
      @settings, @taken, @flash = settings, [], 0
      @terminal = Reflex::Terminal.new.spawn chdir: chdir
      @view     = create_view font_size
      add @view
      # after the view, which the frame moved and resized is saved by
      self.frame = frame
    end

    def copyable?()
      @terminal.selection?
    end

    def copy()
      text = @terminal.selected_text
      Reflex::Clipboard.text = text unless text.empty?
    end

    def pasteable?()
      !clipboard.empty?
    end

    def paste()
      return unless pasteable?
      @terminal.scroll_to 0 if @terminal.scroll != 0
      @terminal.paste clipboard
    end

    def font_size()
      @view.font_size
    end

    def bigger_font()
      self.font_size = font_size + FONT_STEP
    end

    def smaller_font()
      self.font_size = font_size - FONT_STEP
    end

    def reset_font()
      self.font_size = FONT_SIZE
    end

    def on_move(e)
      super
      save_later
    end

    def on_resize(e)
      super
      save_later
    end

    def on_close(e)
      super
      @save_timer&.stop
      save
      # or the shell goes on with no window
      @terminal.close
    end

    private

    def create_view(font_size)
      view = Reflex::TerminalView.new(
        terminal: @terminal, font_size: font_size.clamp(FONT_SIZES))

      view.after(:on_attach) {|_| view.focus}
      view.after(:on_update) {|_| close_on_exit}
      view.after(:on_bell)   {|_| flash}
      view.after(:on_draw)   {|e| draw_flash e}

      view.before(:on_key_down) {|e| :skip if run_shortcut e}
      view.before(:on_key_up)   {|e| :skip if @taken.delete e.code}

      # on the release, not the press: a native menu runs an event loop of its
      # own and swallows the mouse up, which would leave the window believing the
      # button was still down and every later drag starting where it was clicked
      view.before(:on_pointer_up) {|e| popup_menu e if e.right?}
      view
    end

    def close_on_exit()
      return if @exited || @terminal.alive?
      @exited = true
      close
    end

    def flash()
      @flash = 0.8

      @flash_timer&.stop
      @flash_timer = @view.interval do
        @flash *= 0.9
        @flash  = 0 if @flash < 0.01
        @view.redraw
        @flash_timer.stop if @flash <= 0
      end
    end

    def draw_flash(e)
      return if @flash <= 0
      e.painter.fill 1, @flash
      e.painter.rect e.bounds
    end

    # Does what the key is the shortcut of, and tells if it is one.
    #
    # The shortcuts of the menu bar come here too: with their items disabled
    # since the menu was open last, and by the keys the layouts put
    # elsewhere. The font is resized only on macos, by command: the keys held
    # with control tell no characters to find a '+' or a '-' of the layout by.
    #
    def run_shortcut(e)
      case [e.chars, e.code, e.modifiers.sort]
      in ['+' | '=', _,                         COMMAND | COMMAND_SHIFT] then bigger_font
      in ['-',       _,                         COMMAND | COMMAND_SHIFT] then smaller_font
      in [_, Reflex::KEY_NUM_PLUS,              COMMAND]                 then bigger_font
      in [_, Reflex::KEY_NUM_MINUS,             COMMAND]                 then smaller_font
      in [_, Reflex::KEY_0 | Reflex::KEY_NUM_0, COMMAND]                 then reset_font
      in [_, Reflex::KEY_C,                     SHORTCUT]                then copy  unless e.repeat?
      in [_, Reflex::KEY_V,                     SHORTCUT]                then paste unless e.repeat?
      else return false
      end

      # the press is taken, so its release has to be taken with it or the
      # child is told a key went up that it never saw go down. The modifier
      # can be let go first, so the key itself is what has to be remembered
      @taken |= [e.code]
      true
    end

    def popup_menu(e)
      menu       = Reflex::Menu.new
      copy_item  = menu.add Reflex::Menu.new('Copy')
      paste_item = menu.add Reflex::Menu.new('Paste')

      copy_item .after(:on_show)  {|_| copy_item .enable copyable?}
      paste_item.after(:on_show)  {|_| paste_item.enable pasteable?}
      copy_item .after(:on_click) {|_| copy}
      paste_item.after(:on_click) {|_| paste}

      menu.popup @view, e.x, e.y
    end

    def clipboard()
      Reflex::Clipboard.text.to_s
    end

    def font_size=(size)
      @view.font_size = size.clamp FONT_SIZES
      save_later
    end

    # not on each of the moves of a drag
    def save_later()
      @save_timer&.stop
      @save_timer = @view.timeout(0.5) {save}
    end

    def save()
      # the frame of the full screen is not the one to come back to
      @settings.set_frame screen.name, frame if screen && !fullscreen?
      @settings.font_size = font_size
      @settings.save
    end
  end
end
