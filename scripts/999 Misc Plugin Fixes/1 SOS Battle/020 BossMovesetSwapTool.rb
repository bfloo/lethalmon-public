module Battle
  module Effects
    class Boss
      # Replace every move of a battler at once, PP reset to max, using the same construction the
      # engine already uses to swap a single move mid-battle (see Battle::Move::Sketch#deal_effect).
      # Standalone: callable from any boss effect, event script or move, not only from the
      # bar-threshold effect registered below.
      # @param battler [PFM::PokemonBattler] battler whose moveset changes
      # @param move_symbols [Array<Symbol>] full replacement moveset, in order
      # @param scene [Battle::Scene]
      def self.swap_moveset(battler, move_symbols, scene)
        battler.moveset.replace(move_symbols.map do |db_symbol|
          skill = PFM::Skill.new(db_symbol)
          Battle::Move[skill.symbol].new(skill.id, skill.pp, skill.ppmax, scene)
        end)
      end
    end
  end
end
