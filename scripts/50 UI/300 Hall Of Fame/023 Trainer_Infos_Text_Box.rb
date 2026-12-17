module UI
  module Hall_of_Fame
    # Class that define the Trainer Infos text box stack
    class Trainer_Infos_Text_Box < SpriteStack
      attr_accessor :difficulty_text

      # Initialize the SpriteStack
      # @param viewport [Viewport]
      def initialize(viewport)
        super(viewport, *initial_coordinates)
        @box = add_sprite(0, 0, box_filename)
        @name = add_text(*name_coordinates, $trainer.name, 0)
        @difficulty_text = add_text(129, 5, 88, 16, set_difficulty, 0)
        @play_time = add_text(*play_time_coordinates, PFM.game_state.trainer.play_time_text, 2, type: Text)
        @name.fill_color = WHITE_COLOR
        @name.draw_shadow = false
        @name.opacity = 0
        @difficulty_text.fill_color = WHITE_COLOR
        @difficulty_text.draw_shadow = false
        @difficulty_text.opacity = 0
        @play_time.fill_color = WHITE_COLOR
        @play_time.draw_shadow = false
        @play_time.opacity = 0
      end


      def set_difficulty
        GlobalHallOfFame.difficulty_text(GlobalHallOfFame.difficulty_mode($game_switches, $game_variables))
      end

    end
  end
end
