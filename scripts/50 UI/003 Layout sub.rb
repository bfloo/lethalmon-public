module UI
  module Message
    module Layout
      # Show a window that tells the player how much money he got
      def show_gold_window
        return if @gold_window && !@gold_window.disposed?

        @gold_window = UI::Window.from_metrics(viewport, 318, 2, 64, 32, position: 'top_right')
        @gold_window.z = z + 1
        @gold_window.sprite_stack.with_surface(0, 0, 44) do
          @gold_window.add_line(0, text_get(11, 6))
          @gold_window.add_line(1, PFM::Text.parse(11, 9, ::PFM::Text::NUM7R => PFM.game_state.money.to_s), 2)
        end
        @sub_stack.push_sprite(@gold_window)
      end
    end
  end
end
