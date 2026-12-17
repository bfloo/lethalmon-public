module PFM
  # Class describing the Hall_of_Fame logic
  class Hall_of_Fame
    # Array containing every victory of the player
    # @return [Array]
    attr_accessor :player_victory
    # Get the game state responsive of the whole game state
    # @return [PFM::GameState]
    attr_accessor :game_state

    # Create a new hall of fame
    # @param game_state [PFM::GameState] variable responsive of containing the whole game state for easier access
    def initialize(game_state = PFM.game_state)
      @player_victory = []
      @game_state = game_state
    end

    # Language-independent identifier of the current difficulty mode, used for storage
    # (register_victory) so the Hall of Fame History can translate it at DISPLAY time
    # instead of freezing it in whatever language was active at the moment of the victory.
    # @return [Symbol]
    def difficulty_mode
      return GlobalHallOfFame.difficulty_mode($game_switches, $game_variables)
    end

    # Register a win in the Pokemon League for the player
    # @param mode [Symbol] the symbol designing the type of victory : possible victory are :league and :title_defense
    def register_victory(mode = :league, trainer_battler: nil)
      pokemon_array = []
      @game_state.actors.each { |pkm| pokemon_array << pkm.clone }
      victory = {
        uid: generate_hall_of_fame_uid,
        mode: mode,
        team: pokemon_array,
        play_time: PFM.game_state.trainer.play_time_text,
        entry_date: Time.new,
        game_mod: difficulty_mode,
        trainer_battler: trainer_battler,
        trainer_name: $trainer.name
      }
      @player_victory << victory
    end

    private

    # Generates a unique identifier for a victory entry, used to deduplicate entries
    # when merging the local Hall of Fame with the Global Hall of Fame file.
    # @return [String]
    def generate_hall_of_fame_uid
      return "#{$trainer&.id || 0}-#{Time.new.strftime('%Y%m%d%H%M%S%L')}-#{rand(1_000_000)}"
    end
  end
end