module UI
  module MoveTeaching
    # UI part displaying the new skill informations in the Skill Learn scene
    class NewSkill < SpriteStack

      # Set the visibility of the sprite. Unlike the core version, the selector is
      # gated by value (like Skill): it must not reappear while the stack is hidden
      # @param value [Boolean] new visibility
      def visible=(value)
        super(value && @data)
        @selector.visible = value && @selected
      end

      private

      # Create the texts of the new skill to learn
      def create_texts
        @new = add_text(*new_text_coordinates, new_text, color: 32)
        @new.draw_shadow = false
        @name = add_text(*name_coordinates, :name, color: 33, type: SymText)
        @name.draw_shadow = false
        @pp_text = add_text(*pp_text_coordinates, text_get(27, 32), color: 33) # PP
        @pp_text.draw_shadow = false
        add_text(*pp_text_value_coordinates, pp_method, color: 32, type: SymText).draw_shadow = false
      end

      # @return Array of coordinates of the "New" text
      def new_text_coordinates
        return 4, 2, 0, 14
      end

      # Return the "New" text
      def new_text
        return ext_text(9004, 1)
      end

      # @return Array of coordinates of the Skill name
      def name_coordinates
        return 66, 2, 0, 14
      end

      # @return Array of coordinates of the Skill pp text
      def pp_text_coordinates
        return 194 + 40, 2, 0, 14
      end

      # @return Array of coordinates of the Skill pp text value
      def pp_text_value_coordinates
        return 194, 2, 0, 14
      end

      # Create some graphics of the new skill to learn
      def create_graphics
        @selector = push(61, -2, new_selector_name, type: Sprite::WithColor)
        stack.rotate!(-1) # Make sure selector is first sprite in stack
        @type = add_sprite(*type_coordinates, nil, type: TypeSprite)
      end

      # @return Array of coordinates of the Skill type
      def type_coordinates
        return 155, 2
      end

      # Return the name of the new_selector file
      # @return [String]
      def new_selector_name
        'skill_learn/new_move_selector'
      end

      # Return the name of the method used to get the PP text
      # @return [Symbol]
      def pp_method
        :pp_text
      end
    end
  end
end
