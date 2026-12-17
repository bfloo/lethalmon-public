module Battle
  module Effects
    class FavourableWeatherCustom < PositionTiedEffectBase
      EFFECTS = {
        weather: {
          by_type: {
            #fire: :sunny,
            #water: :rain,
            #ice: :hail,
            #rock: :sandstorm,
            #steel: :sandstorm,
            #ground: :sandstorm
          }.freeze,

          by_creature: {
            sandslash: :hail,
            dracovish: :rain,
            lycanroc: :sandstorm,
            charizard: :sunny,
            landorus: :sandstorm,
            zapdos: :rain,
            darmanitan: :hail,
            venusaur: :sunny,
            basculegion: :rain,
            tornadus: :sunny,
            swampert: :rain,
            froslass: :hail
          }.freeze
        },
        terrain: {
          by_type: {
            #electric: :electric_terrain,
            #psychic: :psychic_terrain,
            #grass: :grassy_terrain,
            #fairy: :misty_terrain
          }.freeze,

          by_creature: {
            lunala: :psychic_terrain,
            xurkitree: :electric_terrain,
            alakazam: :psychic_terrain,
            regieleki: :electric_terrain,
            lucario: :psychic_terrain,
            azelf: :psychic_terrain,
            hawlucha: :misty_terrain,
            raichu: :electric_terrain,
            rillaboom: :grassy_terrain
          }.freeze
        }
      }.freeze

      # Function called when a Pokemon has actually switched with another one
      # @param handler [Battle::Logic::SwitchHandler]
      # @param who [PFM::PokemonBattler] Pokemon that is switched out
      # @param with [PFM::PokemonBattler] Pokemon that is switched in
      def on_switch_event(handler, who, with)
        return if with.bank != 1

        creature = with.db_symbol
        type = data_type(with.type1).db_symbol

        weather = resolve_effect(:weather, type: type, creature: creature)
        handle_weather_change(weather) if weather

        terrain = resolve_effect(:terrain, type: type, creature: creature)
        handle_field_terrain_change(terrain) if terrain
      end

      # Function giving the name of the effect
      # @return [Symbol]
      def name
        return :favourable_weather_custom
      end

      private

      # Resolve the weather or terrain to set based on the type or the creature
      # @param kind [Symbol] :weather or :terrain
      # @param type [Symbol] type of the Pokemon that switched in
      # @param creature [Symbol] db_symbol of the Pokemon that switched in
      # @return [Symbol, nil] the weather or terrain to set, nil if no weather or terrain should be set
      def resolve_effect(kind, type:, creature:)
        configuration = EFFECTS.fetch(kind)
        by_type = configuration[:by_type]
        by_creature = configuration[:by_creature]

        value = by_type[type]
        return value if value

        return by_creature[creature]
      end

      # Function that handle the weather change when a Pokemon switch in
      # @param weather_db_symbol [Symbol] db_symbol of the weather to apply
      def handle_weather_change(weather_db_symbol)
        @logic.fterrain_change_handler.fterrain_change(:none) unless @logic.field_terrain_effect.none?
        @logic.weather_change_handler.weather_change_with_process(weather_db_symbol, Float::INFINITY)
      end

      # Function that handle the field terrain change when a Pokemon switch in
      # @param field_terrain_db_symbol [Symbol] db_symbol of the field terrain to apply
      def handle_field_terrain_change(field_terrain_db_symbol)
        @logic.weather_change_handler.weather_change(:none, Float::INFINITY) unless $env.normal?
        @logic.fterrain_change_handler.fterrain_change_with_process(field_terrain_db_symbol, Float::INFINITY)
      end
    end
  end
end