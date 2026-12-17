module GamePlay
  class Shop
    include UI::Shop
    # Create the generic background for the UI
    def create_base_ui
      @base_ui = UI::OptionsUI.new(@viewport, hide_background_and_button: true)
    end

    # Method that calls all the informations updating method of the description window
    def update_item_desc
      update_item_desc_name(data_item(@list_item[@index]).name)
      update_item_desc_text(data_item(@list_item[@index]).description)
      update_move_info(data_item(@list_item[@index]))
      update_nb_item($bag.item_quantity(@list_item[@index]))
      update_in_stock_item(@item_quantity[@index]) if @item_quantity != []
    end

    # Update the move info of the shown item (TM/HM only)
    # @param item [Studio::Item]
    def update_move_info(item)
      @item_desc_window.move = item.is_a?(Studio::TechItem) ? PFM::Skill.new(item.move) : nil
    end
  end
end