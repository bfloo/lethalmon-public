module UI
  # HUD of the dungeon timer (top right, on map and in battle) with the moment of the day of the dungeon cycle
  class DungeonTimerHUD < SpriteStack
    # Full screen icon (graphics/interface)
    BACKGROUND = 'dungeon_timer_bg'
    # Optional full screen icon of each moment (graphics/interface)
    MOMENT_ICON = 'dungeon_moment_%<moment>s'
    # Color of the texts
    TEXT_COLOR = 9
    # Color of the timer under DungeonTimer::WARNING_SECONDS
    WARNING_COLOR = 21
    # Half period of the blinking (frames)
    BLINK_FRAMES = 20

    # @param viewport [Viewport]
    def initialize(viewport)
      super(viewport)
      add_background(BACKGROUND)
      @moment_icon = add_sprite(0, 0, NO_INITIAL_IMAGE)
      @text = add_text(252, 10, 40, 20, nil.to_s, 2, 1, color: TEXT_COLOR)
      @moment_text = add_text(212, 31, 80, 16, nil.to_s, 2, 1, color: TEXT_COLOR)
      @seconds = nil
      @moment = :none
      update
    end

    # Update the timer, its blinking and the moment
    def update
      seconds = ::DungeonTimer.remaining_seconds
      if seconds != @seconds
        @seconds = seconds
        @text.text = ::DungeonTimer.format_time(seconds)
        @text.load_color(warning? ? WARNING_COLOR : TEXT_COLOR)
      end
      @text.visible = !blinking? || seconds == 0 || (Graphics.frame_count / BLINK_FRAMES).even?
      update_moment
    end

    private

    # Update the name and icon of the moment
    # @note The icon is removed rather than hidden: SpriteStack#visible= would show it again
    def update_moment
      moment = ::DungeonDayCycle.moment
      return if moment == @moment

      @moment = moment
      @moment_text.text = moment ? ::DungeonDayCycle.moment_name(moment) : nil.to_s
      icon = moment && format(MOMENT_ICON, moment: moment)
      if icon && RPG::Cache.interface_exist?(icon)
        @moment_icon.set_bitmap(icon, :interface)
      else
        @moment_icon.bitmap = nil
      end
    end

    # @return [Boolean]
    def warning?
      return @seconds <= ::DungeonTimer::WARNING_SECONDS
    end

    # @return [Boolean]
    def blinking?
      return @seconds <= ::DungeonTimer::BLINK_SECONDS
    end
  end
end
