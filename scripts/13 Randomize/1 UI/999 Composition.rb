module UI
  module ChooseStarter
    # Orchestrator for the starter selection screen.
    # Creates and coordinates sub-components: EggGrid, PokemonPreview, ADN.
    class Composition < SpriteStack
      EGG_ROWS = 2
      EGG_COLS = 3

      # Get the egg grid component
      # @return [UI::ChooseStarter::EggGrid]
      attr_reader :egg_grid

      # @param viewport [Viewport] the viewport for sprite rendering
      # @param list_creature [Array<PFM::Pokemon>] the raw list of available starter Pokemon
      def initialize(viewport, list_creature)
        super(viewport, 0, 0, default_cache: :interface)
        @animation_handler = Yuki::Animation::Handler.new
        create_graphics(list_creature)
        play_pokemon_sounds
      end

      # Get the currently selected egg index
      # @return [Integer]
      def selected_index
        return @egg_grid.selected_index
      end

      # Update the currently selected egg index
      # @param index [Integer] the new selected index
      def selected_index=(index)
        return if index == @egg_grid.selected_index
        return if index.negative? || index >= @egg_grid.eggs.size

        @egg_grid.selected_index = index
        @pokemon_preview.selected_index = index
        update_adn
      end

      # @return [PFM::Pokemon, nil] the pokemon at the current selection
      def selected_pokemon
        return @egg_grid.selected_pokemon
      end

      # Find the index of the egg the mouse is hovering over
      # @return [Integer, nil] the index of the hovered egg, or nil if none
      def find_hovered_egg_index
        return @egg_grid.find_hovered_egg_index
      end

      # Update all animations each frame
      def update
        @adn_left&.update
        @adn_right&.update
        return if @animation_handler.empty?

        @animation_handler.update
      end

      # Tell if all animations are done
      # @return [Boolean]
      def done?
        return @animation_handler.done?
      end

      private

      # Create all graphical sub-elements
      # @param list_creature [Array<PFM::Pokemon>] the raw list of starter Pokemon
      def create_graphics(list_creature)
        create_table
        @egg_grid = EggGrid.new(@viewport, list_creature)
        @pokemon_preview = PokemonPreview.new(@viewport, @egg_grid.eggs)
        create_adn
        create_filters
      end

      # Create the background table sprites
      def create_table
        add_sprite(0, 0, 'starter/01 Fond')
        add_sprite(0, 0, 'starter/02 Ombre 1 (optionnel)')
        add_sprite(0, 0, 'starter/a_table')
        add_sprite(0, 0, 'starter/06 Ombre oeufs')
      end

      # Create the filter overlay sprites
      def create_filters
        add_sprite(0, 0, 'starter/04 Filtre 1 Ecran')
        add_sprite(0, 0, 'starter/05 Filtre 2 Ecran')
      end

      # Create the left and right ADN sprites and register them in the SpriteStack
      def create_adn
        pokemon = @egg_grid.selected_pokemon
        resource = select_adn_resource(pokemon)

        @adn_left = ADN.new(@viewport, 120, 1, resource)
        @adn_right = ADN.new(@viewport, 120, 1, resource)
        @adn_right.x = 320 - 96 - 20
        @adn_right.y = 25

        push_sprite(@adn_left)
        push_sprite(@adn_right)
      end

      # Update ADN resource and play sounds for the current selection
      def update_adn
        pokemon = @egg_grid.selected_pokemon
        resource = select_adn_resource(pokemon)

        @adn_left.update_resource(resource)
        @adn_right.update_resource(resource)

        play_pokemon_sounds
      end

      # Play cry and shiny sounds for the current selection
      def play_pokemon_sounds
        pokemon = @egg_grid.selected_pokemon
        Interpreter.new.cry_pokemon(pokemon.id) if pokemon&.id
        Audio.se_play('audio/se/shiny_se_arceus', 100, 100) if pokemon&.shiny?
      end

      # Select the appropriate ADN sprite resource based on shininess
      # @param pokemon [PFM::Pokemon, nil] the pokemon to check
      # @return [String] the resource path for the ADN sprite
      def select_adn_resource(pokemon)
        return pokemon&.shiny? ? 'starter/adn_s' : 'starter/adn'
      end
    end
  end
end
