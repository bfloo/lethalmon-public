module BattleUI
  class InfoBar < UI::SpriteStack
    class ReserveHP < ShaderedSprite
      # Create a new ReserveHP sprite.
      # @param viewport [Viewport]
      def initialize(viewport, index, *args)
        super(viewport)
        @index = index
        set_bitmap(reserve_hp_filename, :interface)
      end

      # Refresh the bar based on the pokemon currently shown in the InfoBar.
      # Hides the slot for non-boss pokemons and sets the filled/empty image
      # according to the boss remaining bar count.
      # @param pokemon [PFM::PokemonBattler]
      def data=(pokemon)
        self.visible = pokemon.boss? && pokemon.bank == 1
        return unless visible

        switch_state(filled: @index < pokemon.nb_bars_hp)
      end
    end
  end
end
