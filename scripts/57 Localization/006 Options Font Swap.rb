# Language change in the Options scene between a Latin language and Chinese / Korean.
#
# The scene only changes the text of its existing Texts (reload_texts). A Text keeps the font it was
# created with (LiteRGSS has no font setter), so going to Korean showed the Hangul with PokemonDS,
# which has none of it: small dots everywhere, and the other way round Fusion Pixel for French.
# When the font family changes, the scene graphics are created again (same option under the cursor).
# The other scenes are created after the Options are closed: they already take the new font.
module Localization
  module OptionsFontSwap
    private

    def create_graphics
      super
      @cjk_font_state = Localization.cjk_fonts?
    end

    def reload_texts
      super
      return if @cjk_font_state == Localization.cjk_fonts?

      rebuild_graphics_for_font
    end

    # Dispose the scene viewports (what Base#dispose does, the message window kept) and create them again
    def rebuild_graphics_for_font
      index = @index
      instance_variables.grep(/viewport/).each do |ivar|
        viewport = instance_variable_get(ivar)
        viewport.dispose if viewport.is_a?(Viewport) && !viewport.disposed?
      end
      create_graphics
      @index = index
      update_list
      @description.data = current_option
    end
  end
end

GamePlay::Options.prepend(Localization::OptionsFontSwap)
