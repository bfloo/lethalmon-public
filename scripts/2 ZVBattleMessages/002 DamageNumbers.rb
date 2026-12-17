module ZVBattleMsg
  # Handle damage popup numbers animation in the battle scene
  class DamageNumbers < UI::SpriteStack
    include Offsets3D
    # Damage value to display as a string based on style
    # @return [String]
    def displayable_value
      value = ''

      case Configs.zv_battle_msg.damage_numbers.measurement
      when :points
        value = @quantity.to_s.to_pokemon_number
      when :percent
        percentage = @target.max_hp > 0 ? (@quantity.to_f * 100 / @target.max_hp).round(1) : 0.0
        percentage = (@quantity.to_f * 100 / @target.max_hp).round(1)
        whole = percentage.to_i
        decimal = ((percentage - whole) * 10).round
        value = if decimal == 0
          whole.to_s.to_pokemon_number
        else
          "#{whole.to_s.to_pokemon_number}.#{decimal.to_s.to_pokemon_number}"
        end
      end

      value += unit
      return value
    end
  end
end