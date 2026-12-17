module UI
  class InputNumber < SpriteStack
    # Patch for InputNumber:
    # - initialize: switch 960 (DJ9) starts at default_number, shops start at 1
    # - create_money: also show money area for step pricing (variable 966)
    # - draw_digits: step pricing via display_price + '0' padding instead of ' '
    module InputNumberPatch
      # @param viewport [Viewport]
      # @param max_digits [Integer] maximum number of digit
      # @param default_number [Integer] default number
      # @param accept_negatives [Boolean] if we can provide negative values
      def initialize(viewport, max_digits, default_number = 0, accept_negatives = false)
        super
        # Switch 960 (DJ9 context) starts at default_number; shops start at 1
        $game_switches[960] ? self.number = default_number : self.number = 1
        @default_number = @number
      end

      private

      # Also create the money area when purchasing steps (variable 966)
      def create_money
        return super if $game_temp.shop_calling
        return unless $game_temp.num_input_variable_id == 966

        current_x = width
        money_width = IMAGE_COMPOSITION[:money_add][-2]
        money_height = IMAGE_COMPOSITION[:money_add][-1]
        @width_accounting_sprites << add_sprite(current_x, 0, IMAGE_SOURCE, rect: IMAGE_COMPOSITION[:money_add])
        @money_text = add_text(current_x + MONEY_PADDING, 0, money_width, money_height, nil.to_s)
      end

      def draw_digits
        display_price

        @number.to_s.rjust(@max_digits, '0').each_char.with_index do |char, index|
          @texts[index].text = char
          @texts[index].load_color((@max_digits - @digit_index - 1) == index ? 1 : 0)
        end
      end

      # Update the price display based on context
      # - Variable 966: step pricing with affordability color
      # - Shop context: linear price formula
      # - Otherwise: no price display
      def display_price
        return unless @money_text

        if $game_temp.num_input_variable_id == 966
          price = StepPricing.calculate_cost($game_variables[967], @number)
          @money_text.text = parse_text(11, 9, /\[VAR NUM7[^\]]*\]/ => price.to_s)
          @money_text.load_color(price > PFM.game_state.money ? 2 : 0)
        elsif $game_temp.shop_calling
          @money_text.text = parse_text(11, 9, /\[VAR NUM7[^\]]*\]/ => (@number * $game_temp.shop_calling).to_s)
        end
      end
    end

    prepend InputNumberPatch
  end
end
