module UI
  module Quest
    # Quest Button UI element
    class QuestButton < SpriteStack
      private

      def create_title
        @title = add_text(26, 5, 235, 13, '', 1, color: 33)
        @title.draw_shadow = false
      end

      # Get the right filepath for the frame
      # @return [String]
      def frame_filepath
        return 'quest/win_active' if @status == :primary
        return 'quest/win_finished' if @status == :finished

        return 'quest/win_active'
      end
    end
  end
end


