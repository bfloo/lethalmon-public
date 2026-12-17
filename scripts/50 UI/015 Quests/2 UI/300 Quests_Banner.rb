module UI
  module Quest
    # Frame UI element for quests
    class QuestFrame < Sprite
      # Initialize the graphism for the shop banner
      # @param viewport [Viewport] viewport in which the Sprite will be displayed
      def initialize(viewport)
        super(viewport)
        create_frame
      end

      def create_frame
        p "create frame"
        # Scene frame
        # @type [Sprite]

        set_bitmap('options/frame_load', :interface)
        @text = UI::SpriteStack.new(viewport)
        @text.add_text(239, 5, 0, 16, ext_text(9006, 16), 1, 1, color: 32)
      end
    end
  end
end
