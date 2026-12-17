module Battle
  module Effects
    class Ability
      # Fix Force Brute (Sheer Force) : le flag @activated n'était jamais remis à false et
      # base_power_multiplier ne vérifiait pas que le lanceur est le porteur du talent.
      # Conséquences : les capacités de statut du porteur (ex. Mur de Fer) restaient bloquées
      # après une capacité boostée, les capacités ennemies étaient boostées ×1,3 et activaient
      # le talent du porteur. Le flag est conservé car lu par Life Orb, Eject Button, Shell Bell,
      # Red Card, Berserk, etc. — il est désormais recalculé à chaque capacité offensive du
      # porteur, et les hooks de prévention n'en dépendent plus.
      class SheerForce < Ability
        # Function called when a status_prevention is checked
        # @param handler [Battle::Logic::StatusChangeHandler]
        # @param status [Symbol] :poison, :toxic, :confusion, :sleep, :freeze, :paralysis, :burn, :flinch, :cure
        # @param target [PFM::PokemonBattler]
        # @param launcher [PFM::PokemonBattler, nil] Potential launcher of a move
        # @param skill [Battle::Move, nil] Potential move used
        # @return [:prevent, nil] :prevent if the status cannot be applied
        def on_status_prevention(handler, status, target, launcher, skill)
          return if target == @target
          return unless skill && launcher == @target
          return unless can_be_boosted?(launcher, target, skill)

          return handler.prevent_change
        end

        # Function called when a stat_increase_prevention is checked
        # @param handler [Battle::Logic::StatChangeHandler] handler use to test prevention
        # @param stat [Symbol] :atk, :dfe, :spd, :ats, :dfs, :acc, :eva
        # @param target [PFM::PokemonBattler]
        # @param launcher [PFM::PokemonBattler, nil] Potential launcher of a move
        # @param skill [Battle::Move, nil] Potential move used
        # @return [:prevent, nil] :prevent if the stat increase cannot apply
        def on_stat_increase_prevention(handler, stat, target, launcher, skill)
          return if target != @target
          return unless skill && launcher == @target
          return unless can_be_boosted?(launcher, target, skill)

          return handler.prevent_change
        end

        # Function called when a stat_decrease_prevention is checked
        # @param handler [Battle::Logic::StatChangeHandler] handler use to test prevention
        # @param stat [Symbol] :atk, :dfe, :spd, :ats, :dfs, :acc, :eva
        # @param target [PFM::PokemonBattler]
        # @param launcher [PFM::PokemonBattler, nil] Potential launcher of a move
        # @param skill [Battle::Move, nil] Potential move used
        # @return [:prevent, nil] :prevent if the stat decrease cannot apply
        def on_stat_decrease_prevention(handler, stat, target, launcher, skill)
          return if target == @target
          return unless skill && launcher == @target
          return unless can_be_boosted?(launcher, target, skill)

          return handler.prevent_change
        end

        # Give the move base power mutiplier
        # @param user [PFM::PokemonBattler] user of the move
        # @param target [PFM::PokemonBattler] target of the move
        # @param move [Battle::Move] move
        # @return [Float, Integer] multiplier
        def base_power_multiplier(user, target, move)
          return 1 unless user == @target

          @activated = can_be_boosted?(user, target, move)
          return 1 unless @activated

          log_data('Base Power increased by 1.3 after Sheer Force activation')
          return 1.3
        end
      end
    end
  end
end
