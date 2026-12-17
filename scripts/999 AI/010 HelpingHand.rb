=begin

Il semblerait qu'il n'est pas nécessaire d'input une heuristique pour baisser la proba de faire
l'attaque dans un combat solo (cf dm Zozo)

module Battle
  module AI
    class MoveHeuristicBase
      class HelpingHand < MoveHeuristicBase
        # Create a new Helping Hand Heuristic
        def initialize
          super(true, true, true)
        end
        
        # Compute the heuristic
        # @param move [Battle::Move]
        # @param user [PFM::PokemonBattler]
        # @param target [PFM::PokemonBattler]
        # @param ai [Battle::AI::Base]
        # @return [Float]
        def compute(move, user, target, ai)
          return ai.scene.logic.move_damage_rng.rand(0.15..0.5) if ai.scene.logic.battle_info.vs_type == 1
          
          return super
        end
      end
      
      register(:s_helping_hand, HelpingHand, 1)
    end
  end
end
=end