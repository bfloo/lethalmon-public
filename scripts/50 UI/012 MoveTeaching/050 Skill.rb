module UI
  # Module holding all the MoveTeaching UI elements
  module MoveTeaching
    # UI part displaying a Skill in the Skill Learn UI
    class Skill < SpriteStack

      private

      # Create the texts of the skill
      def create_texts
        @name = add_text(*name_coordinates, :name, color: 33,type: SymText)
        @name.draw_shadow = false
        @pp_text = add_text(*pp_text_coordinates, text_get(27, 32), color: 33) # PP
        @pp_text.draw_shadow = false
        add_text(*pp_text_value_coordinates, pp_method, type: SymText, color: 32).draw_shadow = false
      end
    end
  end
end
