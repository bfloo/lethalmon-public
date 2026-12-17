module GamePlay
  module HallOfFameRegisterVictory
    def initialize(filename_bgm = DEFAULT_BGM, context_of_victory = :league)
      @pending_victory_mode = HallOfFameHistory.open_mode.nil? ? context_of_victory : nil
      super
    end

    def create_graphics
      super
      return unless @pending_victory_mode

      filename = @party_battler&.trainer_battler_filename || ''
      PFM.game_state.hall_of_fame.register_victory(@pending_victory_mode, trainer_battler: filename)
      @pending_victory_mode = nil
    end
  end

  Hall_of_Fame.prepend(HallOfFameRegisterVictory)
end