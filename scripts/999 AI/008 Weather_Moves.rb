module Battle
  module AI
    class MoveHeuristicBase
      class Weather_Moves < MoveHeuristicBase
        WEATHER_MOVES = {
          rain_dance: :rain,
          sunny_day: :sunny,
          sandstorm: :sandstorm,
          hail: :hail,
          snowscape: :snow
        }
        # Create a new Heuristic for weather moves
        def initialize
          super(true, false, true)
        end
        # Compute the heuristic
        # @param move [Battle::Move]
        # @param user [PFM::PokemonBattler]
        # @param target [PFM::PokemonBattler]
        # @param ai [Battle::AI::Base]
        # @return [Float]
        def compute(move, user, target, ai)
          weather_handler = ai.scene.logic.weather_change_handler
          return super * ai.scene.logic.move_damage_rng.rand(0.15..0.5) unless weather_handler.weather_appliable?(WEATHER_MOVES[move.db_symbol])
          
          return super
        end
      end
      register(:s_weather, Weather_Moves, 1)
    end
  end
end