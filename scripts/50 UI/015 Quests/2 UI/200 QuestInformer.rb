module UI
  # UI element shown on the screen to inform the player a quest was started, failed or finished
  class QuestInformer < SpriteStack
    # Create a new quest informer UI
    # @param viewport [Viewport]
    # @param name [String] Name of the quest
    # @param quest_status [Symbol] status of quest (:new, :completed, :failed)
    # @param index [Integer] index of the quest
    def initialize(viewport, name, quest_status, index)
      super(viewport, 0, BASE_Y + index * OFFSET_Y)
      @background = add_background('quest/quest_bg')
      @background.opacity = 0
      text = ext_text(9000, quest_status == :new ? 147 : (quest_status == :completed ? 148 : 149))
      @info_text = add_text(0, 3, 0, 16, text, 0, 1, color: 32)
      @name_text = add_text(@info_text.real_width + OFFSET_TEXT_X, 3, 0, 16, name, 0, 1, color: 32)
      @max_x = (viewport.rect.width - @name_text.real_width) / 2
      @info_ini_x = @info_text.x = -(@max_x * 2 + @name_text.x)
      @name_ini_x = @name_text.x = -(@max_x * 2)
      @counter = 0
      play_sound(index)
    end

    private

    # Play the Quest got sound
    # @param index [Integer]
    def play_sound(index)
      return unless index == 0

      Audio.se_play("audio/se/take_quest")
    end
  end
end
