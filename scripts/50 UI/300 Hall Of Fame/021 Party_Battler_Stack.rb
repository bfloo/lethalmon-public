module UI
  module Hall_of_Fame
    class Party_Battler_Stack < SpriteStack
      attr_reader :trainer_battler_filename
      # Initialize the SpriteStack
      # @param viewport [Viewport]
      def initialize(viewport)
        super(viewport)
        @pokemon_arr = Array.new($actors.size) { |i| add_sprite(*pkm_initial_coordinates(i), NO_INITIAL_IMAGE, type: PokemonFaceSprite) }
        @pokemon_arr.reverse!
        gender = $game_switches[1] ? '_f' : '_m'
        gp = $game_player
        filename = "tcard/#{gp.charset_base}#{gender}" if RPG::Cache.interface_exist?("tcard/#{gp.charset_base}#{gender}")
        filename ||= "tcard/#{$game_player.charset_base}"
        @trainer_battler_filename = filename
        @trainer_battler = add_sprite(*trainer_initial_coordinates, filename)
        @pokemon_arr.each_with_index { |sprite, index| sprite.data = ($actors[index]) }
      end
    end
  end
end