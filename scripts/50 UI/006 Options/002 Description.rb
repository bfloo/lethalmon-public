module UI
  module Options
    # Class that shows the option description
    class Description < SpriteStack

      private

      def create_sprites
        add_background('options/description')
        @name = add_text(26, 14, 110, 13, :name, 1, outlinesize = 1, type: SymText, color: 32)
        #@name.draw_shadow = false
        @descr = add_text(11, 38, 140, 16, :description, type: SymMultilineText, color: 33)
        @descr.draw_shadow = false
      end
    end
  end
end
