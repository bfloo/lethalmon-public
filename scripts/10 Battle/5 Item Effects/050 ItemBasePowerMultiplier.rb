module Battle
  module Effects
    class Item
      class BasePowerMultiplier < Item
        register(:fairy_feather) { |_, _, move| move.type_fairy? }
      end
    end
  end
end