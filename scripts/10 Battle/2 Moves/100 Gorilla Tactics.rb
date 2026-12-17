module Battle
  module Effects
    class Ability
      class GorillaTactics < Ability
        private

        # Checks if the user can use the move
        # @param user [PFM::PokemonBattler]
        # @param move [Battle::Move]
        # @return [Boolean]
        def can_be_used?(user, move)
          return true if user != @target

          # Ignore les attaques empêchées avant leur lancement (cf. 0 Temporaire/4 Battle Other/155)
          return user.choice_lock_allows?(move)
        end
      end
    end
  end
end
