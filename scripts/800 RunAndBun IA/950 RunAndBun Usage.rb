# Where the Run & Bun AI is used: Elite Four, Vaelis and final boss, in hardcore mode,
# plus the Elite Four and Vaelis rematches of infinite mode (the final boss is never fought there).
#   - battles built in a script: call run_and_bun_ai(bi) right after add_trainer / add_party
#   - battles started from an event: start_trainer_battle(901, disable: 'C', enable: 'A', run_and_bun: true)
# Outside hardcore and infinite mode (or while ENABLED is false) both do nothing: the trainer keeps the AI level set in Studio.
module Battle
  module AI
    class RunAndBun < Base
      # Master toggle: false ignores every run_and_bun: true / run_and_bun_ai(bi), even in hardcore mode
      ENABLED = true

      # Is the Run & Bun AI used in the current game? (hardcore mode, or infinite mode rematches)
      # @return [Boolean]
      def self.enabled?
        ENABLED && ($game_switches[Yuki::Sw::HARDCORE_MODE] || $game_switches[Yuki::Sw::INFINITE_MODE]) == true
      end
    end
  end

  class Logic
    class BattleInfo
      # Gives the Run & Bun AI to the trainer started with start_trainer_battle(..., run_and_bun: true)
      module RunAndBunTrainerBattle
        def from_old_psdk_settings(id_trainer1, *args)
          battle_info = super
          if id_trainer1 == $game_temp.run_and_bun_trainer_id && AI::RunAndBun.enabled?
            battle_info.ai_levels[1][0] = AI::RunAndBun::LEVEL
          end
          battle_info
        ensure
          $game_temp.run_and_bun_trainer_id = nil
        end
      end

      class << self
        prepend RunAndBunTrainerBattle
      end
    end
  end
end

class Game_Temp
  # Studio ID of the trainer whose next battle uses the Run & Bun AI (see start_trainer_battle)
  # @return [Integer, nil]
  attr_accessor :run_and_bun_trainer_id
end

class Interpreter
  # Run & Bun option of start_trainer_battle
  module RunAndBunTrainerBattle
    # @param run_and_bun [Boolean] true to use the Run & Bun AI in hardcore / infinite mode
    def start_trainer_battle(trainer_id, run_and_bun: false, **kwargs, &block)
      $game_temp.run_and_bun_trainer_id = run_and_bun ? trainer_id : nil
      super(trainer_id, **kwargs, &block)
    end
  end
  prepend RunAndBunTrainerBattle

  # Gives the Run & Bun AI to the last enemy trainer added to the battle (hardcore / infinite mode only)
  # @param battle_info [Battle::Logic::BattleInfo]
  def run_and_bun_ai(battle_info)
    return unless Battle::AI::RunAndBun.enabled?

    battle_info.ai_levels[1][-1] = Battle::AI::RunAndBun::LEVEL
  end
end
