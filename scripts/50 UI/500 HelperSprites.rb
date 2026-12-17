module UI
  # Sprite that show the actual item held if the Pokemon is holding one
  class RealHoldSprite < Sprite
    # Set the Pokemon used to show the hold image
    # @param pokemon [PFM::Pokemon, nil]
    def data=(pokemon)
      return (self.visible = false) unless pokemon

      item_id = ($game_temp.in_battle ? (pokemon.battle_item || pokemon.item_holding) : pokemon.item_holding) || 0
      self.visible = item_id.positive?
      set_bitmap(data_item(item_id).icon, :icon) if visible
    end
  end
end
