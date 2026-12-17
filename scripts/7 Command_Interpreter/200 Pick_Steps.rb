class Interpreter 
  def pick_steps(id_var, count = 1, text_id: 4, color: 11)
    $game_variables[id_var] += count
    $game_variables[Yuki::Var::Picked_Item] += 1
    add_steps_show_message_got(id_var, text_id, color, count: count)
    delete_this_event_forever
  end
  
  def add_steps_show_message_got(id_var, text_id, color, end_color = 10, count: 1)
    Audio.me_play('audio/me/lethalmon_got_more_steps', 100)
    MESSAGES[:steps_got_text] = proc { ext_text(0, 0) }
    show_steps_message(
      :steps_got_text,
      header: SYSTEM_MESSAGE_HEADER,
      PFM::Text::TRNAME[0] => $trainer.name,
      '[VAR 1402(0001)]' => "\\c[#{color}]#{count}",
      '[VAR 1402(0002)]' => "\\c[#{end_color}]",
      '[VAR 1402(0003)]' => "[WAIT 120]"
    )
    return nil
  end
  
  def show_steps_message(message_name, opts = nil)
    message_text = load_message(message_name, opts)
    if is_a?(Interpreter)
      message(message_text)
    elsif is_a?(Scene_Map) || is_a?(GamePlay::Base)
      display_message(message_text)
    else
      $scene.display_message(message_text)
    end
  end

  # Pick an item on the ground (and delete the event)
  # @param item_id [Integer, Symbol] id of the item in the database
  # @param count [Integer] number of item
  # @param no_delete [Boolean] if the event should not be delete forever
  def pick_item(item_id, count = 1, no_delete = false)
    $game_variables[Yuki::Var::Picked_Item] += 1
    add_item(item_id, no_delete, text_id: 4, count: count)
  end

  def pick_random_treasure

    pool = %i[little_nugget ability_patch herbe_fraiche corail_rose sea_shell poke_ball great_ball ultra_ball potion super_potion
      fresh_water soda_pop heal_powder oran_berry persim_berry pecha_berry rawst_berry aspear_berry chesto_berry cheri_berry
      bridge_mail_t reply_mail jolie_pierre grass_gem ground_gem rock_gem normal_gem tiny_mushroom pearl
    ]

    pick_item(pool.sample)
  end
end