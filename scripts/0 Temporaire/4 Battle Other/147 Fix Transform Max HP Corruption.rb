module PFM
  class PokemonBattler
    module KeepOwnMaxHPThroughTransform
      # @return [Integer]
      def base_hp
        return @original.base_hp if @transform

        super
      end

      # @return [Integer]
      def ev_hp
        return @original.ev_hp if @transform

        super
      end

      # PFM::Pokemon#max_hp reads @ev_hp directly (copied from the target by
      # Transform) and checks db_symbol (also copied), so overriding ev_hp alone
      # is not enough: a HP-EV'd Mew transforming into a 0 EV foe ends up with
      # hp > max_hp and crashes on the next heal (Leftovers → clamp(1, negative)).
      # @return [Integer]
      def max_hp
        return super unless @transform
        return 1 if @original.db_symbol == :shedinja

        return ((@iv_hp + 2 * base_hp + ev_hp / 4) * @level) / 100 + 10 + @level
      end
    end
    prepend KeepOwnMaxHPThroughTransform
  end
end
