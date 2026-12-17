module Battle
  module Effects
    class Ability
      # From the turn this ability becomes active, then every 2 turns, inflicts a random primary
      # status (poison, paralysis, sleep, burn or freeze —
      # never confusion/infatuation) on the opposing side. Announces itself the same way a real
      # ability does: the name banner (show_ability), then the normal status-inflicted message —
      # nothing shows if the roll can't actually land (status already set, type immunity, etc.).
      # @note Studio data: Data/Studio/abilities/malediction_du_neant.json (id/textId 311).
      class MaledictionDuNeant < Ability
        # Statuses this ability can inflict.
        STATUSES = %i[poison paralysis sleep burn freeze].freeze
        # Number of turns between two procs.
        PERIOD = 2

        # Function called at the end of a turn
        # @param logic [Battle::Logic] logic of the battle
        # @param scene [Battle::Scene] battle scene
        # @param battlers [Array<PFM::PokemonBattler>] all alive battlers
        def on_end_turn_event(logic, scene, battlers)
          return unless battlers.include?(@target)
          return if @target.dead?

          @turns = (@turns || 0) + 1
          return unless ((@turns - 1) % PERIOD).zero?

          foe_bank = @target.bank.zero? ? 1 : 0
          status = STATUSES.sample
          logic.alive_battlers(foe_bank).each do |foe|
            # Never overrides an existing status, and never announces the attempt when it can't
            # land — no "but X is already paralyzed!"-style message, just a silent no-op.
            next if foe.status?
            next unless logic.status_change_handler.status_appliable?(status, foe, @target)

            scene.visual.show_ability(@target)
            logic.status_change_handler.status_change_with_process(status, foe, @target)
          end
        end
      end

      register(:malediction_du_neant, MaledictionDuNeant)
    end
  end

  # Levitate's own immunities (ground moves via #grounded?, Sky Drop, Inverse Battle's special case
  # for Ground-type moves) are all keyed off has_ability?(:levitate) directly rather than through a
  # pluggable ability effect, so folding them into Malédiction du Néant means teaching has_ability?
  # itself to treat the two as equivalent — Giratina shouldn't lose its Ground immunity just because
  # this ability replaces Levitate when it respecs mid-fight (see
  # 999 Misc Plugin Fixes/1 SOS Battle/040 BossRespecEffect.rb).
  module PokemonBattlerMaledictionDuNeantLevitate
    def has_ability?(db_symbol)
      return true if db_symbol == :levitate && super(:malediction_du_neant)

      return super
    end
  end

  PFM::PokemonBattler.prepend(PokemonBattlerMaledictionDuNeantLevitate)
end
