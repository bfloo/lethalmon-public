module UI
  # Sprite that show the 1st type of the Pokemon
  class BattleType1Sprite < SpriteSheet
    # Create a new Type Sprite
    # @param viewport [Viewport, nil] the viewport in which the sprite is stored
    # @param from_pokedex [Boolean] if the type is the Pokedex type (other source image)
    def initialize(viewport, from_pokedex = false)
      super(viewport, 1, each_data_type.size)
      load_texture(from_pokedex)
    end

    # Set the Pokemon used to show the type
    # @param pokemon [PFM::Pokemon, nil]
    def data=(pokemon)
      self.sy = effective_type_source(pokemon).send(*data_source) if (self.visible = (pokemon ? true : false))
    end

    private

    # Returns the Pokemon whose types should be visually displayed.
    # If the battler is under an active Illusion and we are not in an Illusion-proof scene,
    # redirects to the illusioned Pokemon so that its types are shown instead of the real ones.
    # Once the illusion is broken (pokemon.illusion becomes nil), falls back to the battler itself.
    # @param pokemon [PFM::Pokemon]
    # @return [PFM::Pokemon]
    def effective_type_source(pokemon)
      return pokemon unless pokemon.respond_to?(:illusion) && pokemon.illusion
      return pokemon if PFM::PokemonBattler::ILLUSION_PROOF_SCENES.include?($scene.class)

      pokemon.illusion
    end

    # Load the graphic resource
    # @param from_pokedex [Boolean] if the type is the Pokedex type (other source image)
    def load_texture(from_pokedex)
      filename = "bat_types_#{$options.language}"
      if from_pokedex
        load(RPG::Cache.pokedex_exist?(filename) ? filename : 'types', :pokedex)
      else
        load(RPG::Cache.interface_exist?(filename) ? filename : 'bat_types', :interface)
      end
    end

    # Retrieve the data source of the type sprite
    # @return [Symbol]
    def data_source
      :type1
    end
  end

  # Sprite that show the 2nd type of the Pokemon
  class BattleType2Sprite < BattleType1Sprite
    private

    # Retrieve the data source of the type sprite
    # @return [Symbol]
    def data_source
      :type2
    end
  end

  # Class that show a type image using an object that responds to #type
  class BattleTypeSprite < BattleType1Sprite
    private

    # Retrieve the data source of the type sprite
    # @return [Symbol]
    def data_source
      :type
    end
  end
end