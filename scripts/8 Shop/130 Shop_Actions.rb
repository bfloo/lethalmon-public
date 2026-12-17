module GamePlay
  class Shop

    def shop_purchase_increment_honor
      purchase_made = $game_variables[Yuki::Var::Purchase_Shop]
      $game_variables[Yuki::Var::Honor_Level] += 1 if purchase_made % 30 == 0 && purchase_made.between?(30, 150)
    end

    # Execute the special offer of the shop when the player bough an item
    # @param quantity [Integer] Number of item bought
    def buy_item_special_offer(quantity)
      if data_item(@list_item[@index]).is_a?(Studio::BallItem) && quantity >= 10
        # Honnor ball gift
        # Pluriel
        if quantity >= 20
         display_message(text_get(11, 32))
        else
         display_message(text_get(11, 321))
        end
        $bag.add_item(:premier_ball, quantity / 10)
      end
    end

    # Ask the player if he wants to buy the item
    # @param price [Integer] price of the item
    # @param item_id [Integer] ID of the item
    # @param quantity [Integer] number of item to buy
    # @return [Boolean] if the buy_item procedure should immediately exit
    def confirm_buy(price, item_id, quantity)
      if quantity > 0
        item_str = quantity > 1 ? ext_text(9001, data_item(item_id).id) : data_item(item_id).exact_name
        message = parse_text(11, 25,
                             ITEM2[0] => item_str,
                             NUM2[1] => quantity.to_s,
                             NUM7R => (quantity * price).to_s)
        # Would you like to buy x item for $y ? Yes / No
        c = display_message(message, 1, text_get(11, 27), text_get(11, 28))
        if c == 0
          $game_variables[Yuki::Var::Purchase_Shop] += quantity
          shop_purchase_increment_honor
        end
        return c != 0
      end
      return true
    end
  end
end