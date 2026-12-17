module UI
  module ChooseStarter
    class EggGrid < SpriteStack
      # Get the currently selected egg index
      # @return [Integer]
      attr_reader :selected_index
      # Get the array of egg hashes ({sprite:, x:, y:, pokemon:, egg_index:})
      # @return [Array<Hash>]
      attr_reader :eggs

      # @param viewport [Viewport] the viewport for sprite rendering
      # @param list_creature [Array<PFM::Pokemon>] the raw list of available starter Pokemon
      def initialize(viewport, list_creature)
        super(viewport, 0, 0, default_cache: :interface)
        @list_creature = list_creature
        @selected_index = 0
        create_grid
        update_cursors
      end

      # Update the currently selected egg index and cursor visibility
      # @param index [Integer] the new selected index
      def selected_index=(index)
        @selected_index = index
        update_cursors
      end

      # @return [PFM::Pokemon, nil] the pokemon at the current selection
      def selected_pokemon
        egg = @eggs[@selected_index]
        return egg.is_a?(Hash) ? egg[:pokemon] : nil
      end

      # Find the index of the egg the mouse is hovering over
      # @return [Integer, nil] the index of the hovered egg, or nil if none
      def find_hovered_egg_index
        @eggs.each_with_index do |egg, index|
          next unless egg[:sprite].simple_mouse_in?

          return index
        end

        return nil
      end

      private

      # Create the full egg grid with cursors and socle decorations
      def create_grid
        random = grid_random
        coords = build_coords
        associations = build_associations(random)
        good_indices = (0..2).to_a.shuffle(random: random)
        broken_indices = (3..5).to_a.shuffle(random: random)
        @eggs, @cursors = build_eggs_and_cursors(coords, associations, good_indices, broken_indices)
      end

      # Build a deterministic Random from the session seed stored in $game_temp.
      # Same seed = same grid layout across scene reopens. Resets on soft reset.
      # @return [Random]
      def grid_random
        seed = $game_temp.instance_variable_get(:@starter_grid_seed)
        return seed ? Random.new(seed) : Random.new
      end

      # Update cursor visibility based on selected index
      def update_cursors
        @cursors.each_with_index do |cursor, index|
          cursor.visible = (index == @selected_index)
        end
      end

      # Builds and returns the coordinates for the 2x3 grid layout.
      #
      # @return [Array<Array<Array<Integer>>>]
      #   An array containing two rows, each row is an array of coordinate pairs [x, y].
      def build_coords
        row1 = [[63, 124], [137, 124], [211, 124]]
        row2 = [[57, 166], [137, 166], [217, 166]]
        return [row1, row2]
      end

      # Builds an array of associations between Pokemon and grid slots.
      # Selects up to 3 non-nil Pokemon as :good slots, fills remaining with :broken,
      # and shuffles the result. This is the single point of randomization.
      #
      # @return [Array<Hash>] An array of hashes with keys:
      #   - :pokemon [PFM::Pokemon, nil] The Pokemon assigned to the slot, or nil if broken.
      #   - :type [Symbol] Either :good or :broken.
      # @param random [Random] the seeded random for deterministic shuffle
      def build_associations(random)
        pokemons = @list_creature.compact.first(3)
        total_slots = build_coords.flatten(1).size
        empty_slots = total_slots - pokemons.size
        good = pokemons.map { |pokemon| next { pokemon: pokemon, type: :good } }
        broken = Array.new(empty_slots) { next { pokemon: nil, type: :broken } }
        return (good + broken).shuffle(random: random)
      end

      # Builds arrays of eggs and cursors based on coordinates and associations.
      #
      # @param coords [Array<Array<Array<Integer>>>] the grid coordinate pairs
      # @param associations [Array<Hash>] the shuffled slot associations
      # @param good_indices [Array<Integer>] sprite indices for good eggs
      # @param broken_indices [Array<Integer>] sprite indices for broken eggs
      # @return [Array<Array>] [eggs, cursors]
      def build_eggs_and_cursors(coords, associations, good_indices, broken_indices)
        eggs = []
        cursors = []

        coords.each_with_index do |row, row_index|
          row.each_with_index do |(x, y), column_index|
            entry = associations[row_index * row.size + column_index]
            egg, cursor = build_single_egg_and_cursor(x, y, entry, good_indices, broken_indices)
            add_socle(row_index, column_index, row.size)

            eggs << egg
            cursors << cursor
          end
        end

        return [eggs, cursors]
      end

      # Builds a single egg sprite and its corresponding cursor sprite.
      #
      # @param x [Integer] the x-coordinate
      # @param y [Integer] the y-coordinate
      # @param entry [Hash] the slot association (:type, :pokemon)
      # @param good_indices [Array<Integer>] sprite indices for good eggs
      # @param broken_indices [Array<Integer>] sprite indices for broken eggs
      # @return [Array<Hash, Sprite>] [egg_hash, cursor_sprite]
      def build_single_egg_and_cursor(x, y, entry, good_indices, broken_indices)
        is_good = entry[:type] == :good
        pokemon = entry[:pokemon]
        egg_index = is_good ? good_indices.pop : broken_indices.pop

        egg_sprite = create_egg_sprite(x, y, egg_index)
        cursor_sprite = create_cursor_sprite(x, y, egg_index)

        egg = { sprite: egg_sprite, x: x, y: y, pokemon: pokemon, egg_index: egg_index }
        return [egg, cursor_sprite]
      end

      # Create an egg sprite at the given position
      # @param x [Integer] the x-coordinate
      # @param y [Integer] the y-coordinate
      # @param egg_index [Integer] the sprite sheet row index
      # @return [Sprite]
      def create_egg_sprite(x, y, egg_index)
        sprite = add_sprite(x, y, 'starter/egg_and_selector')
        sprite.src_rect.set(0, egg_index * 60, 46, 60)
        return sprite
      end

      # Create a cursor sprite at the given position (initially hidden)
      # @param x [Integer] the x-coordinate
      # @param y [Integer] the y-coordinate
      # @param egg_index [Integer] the sprite sheet row index
      # @return [Sprite]
      def create_cursor_sprite(x, y, egg_index)
        sprite = add_sprite(x, y, 'starter/egg_and_selector')
        sprite.src_rect.set(46, egg_index * 60, 46, 60)
        sprite.visible = false
        return sprite
      end

      # Adds a socle sprite after the last column of each row.
      # @param row_index [Integer] the current row index
      # @param column_index [Integer] the current column index
      # @param row_size [Integer] the total number of columns in the row
      def add_socle(row_index, column_index, row_size)
        return unless column_index == row_size - 1

        case row_index
        when 0 then add_sprite(0, 0, 'starter/08 Socles Rang 1')
        when 1 then add_sprite(0, 0, 'starter/10 Socles Rang 2')
        end
      end
    end
  end
end
