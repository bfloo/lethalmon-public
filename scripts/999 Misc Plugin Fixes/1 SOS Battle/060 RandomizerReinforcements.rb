module SOSBattles
  class ReinforcementFactory
    # Reinforcements drawn from the original data (the tile's encounter group, the cast a scripted battle imposes) go
    # through the randomizer like any encounter. The ones drawn from the caller (its own kind, its family, the pool
    # declared for its species) already follow the caller's randomized species
    module RandomizerReinforcements
      private

      def imposed_species(caller_battler, sos_request)
        return randomized_reinforcement(super)
      end

      def draw_group_member(encounter)
        return randomized_reinforcement(super)
      end

      # @param creature [PFM::Pokemon, nil]
      # @return [PFM::Pokemon, nil]
      def randomized_reinforcement(creature)
        return creature && PFM.game_state.randomizer.randomize_wild(creature)
      end
    end

    singleton_class.prepend(RandomizerReinforcements)
  end
end

module Battle
  module Effects
    class Boss
      class BossCall
        # A forced boss reinforcement (Kyogre's Azumarill, Rayquaza's Arctozolt…) is randomized like its boss
        module RandomizerReinforcement
          private

          # @param config [Hash]
          # @return [PFM::Pokemon, nil]
          def build_creature(config)
            creature = super
            return creature && PFM.game_state.randomizer.randomize_wild(creature)
          end
        end

        prepend RandomizerReinforcement
      end
    end
  end
end
