module GamePlay
  # Scene for choosing a starter Pokemon from a randomized egg grid
  class ChooseStarter < BaseCleanUpdate::FrameBalanced
    EGG_ROWS = UI::ChooseStarter::Composition::EGG_ROWS
    EGG_COLS = UI::ChooseStarter::Composition::EGG_COLS

    # Game variables storing the starter species IDs
    STARTER_VARIABLE_IDS = [798, 799, 800]

    # @param list_creature [Array<PFM::Pokemon>] the list of available starter Pokemon
    def initialize(list_creature)
      super()
      @running = true
      @row = 0
      @col = 0
      @list_creature = list_creature
      re_randomize_starters
    end

    # Returns the original index of a given Pokemon in the creature list
    # @param pokemon [PFM::Pokemon] the pokemon whose original index is to be retrieved
    # @return [Integer, nil] the original index, or nil if not found
    def get_original_index(pokemon)
      return @list_creature.index(pokemon)
    end

    # Convert row/col to a 1D grid index
    # @return [Integer]
    def grid_index
      return @row * EGG_COLS + @col
    end

    # Update the scene graphics each frame
    def update_graphics
      @base_ui.update_background_animation
      @composition.update
    end

    private

    # Create all graphical elements for the scene
    def create_graphics
      create_viewport
      create_base_ui
      create_composition
      Graphics.sort_z
    end

    # Create the base UI with control button texts
    def create_base_ui
      @base_ui = UI::GenericBase.new(@viewport, button_texts, hide_background_and_button: true)
    end

    # @return [Array<String, nil>] the button label texts for the base UI
    def button_texts
      return [ext_text(9000, 117), nil, nil, ext_text(9000, 115)]
    end

    # Create the main UI composition
    def create_composition
      @composition = UI::ChooseStarter::Composition.new(@viewport, @list_creature)
    end

    # Re-randomize the starters once per game session (resets on soft reset / load game).
    # Updates the list in-place so the event's @array stays in sync.
    def re_randomize_starters
      return keep_starter_species if $game_temp.instance_variable_get(:@starters_randomized)

      ids = $game_switches[108] ? Randomize.randomize_all : Randomize.randomize_starters
      ids.first(3).each_with_index do |id, index|
        template = @list_creature[index]
        creature = PFM::Pokemon.generate_from_hash(id: id, level: template.level, captured_in: template.captured_in)
        # Randomizer (given Pokemon): the screen shows the Pokemon the player will actually receive
        creature = PFM.game_state.randomizer.randomize_given_pokemon(creature)
        $game_variables[STARTER_VARIABLE_IDS[index]] = creature.id
        @list_creature[index] = creature
      end
      $game_temp.instance_variable_set(:@starter_grid_seed, Random.new_seed)
      $game_temp.instance_variable_set(:@starters_randomized, true)
    end

    # The starters of this session are already drawn (rebuilt by the event from variables 798-800):
    # the Randomizer must not change them again when the player receives one
    def keep_starter_species
      @list_creature.compact.each(&:keep_species_from_randomizer)
    end
  end
end

GamePlay.choose_starter_class = GamePlay::ChooseStarter
