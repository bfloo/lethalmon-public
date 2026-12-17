PFM::ItemDescriptor.define_on_creature_use(Studio::ConstantHealItem) do |item, creature, scene|
  heal_item = Studio::ConstantHealItem.from(item)

  missing_hp = creature.max_hp - creature.hp
  max_item_amount = missing_hp / heal_item.hp_count
  max_item_amount += 1 if missing_hp % heal_item.hp_count != 0

  $game_temp.num_input_variable_id = Yuki::Var::EnteredNumber
  $game_temp.num_input_digits_max = $bag.item_quantity(item.db_symbol).to_s.size
  $game_temp.num_input_start = [$bag.item_quantity(item.db_symbol), max_item_amount].min
  PFM::Text.set_item_name(item.exact_name)
  scene.display_message(parse_text(22, 198))

  quantity = $game_variables[Yuki::Var::EnteredNumber]
  original_hp = creature.hp
  creature.hp += heal_item.hp_count * quantity
  creature.loyalty -= Studio::HealingItem.from(item).loyalty_malus * quantity
  diff = creature.hp - original_hp
  message = parse_text(22, 109, PFM::Text::PKNICK[0] => creature.given_name, PFM::Text::NUM3[1] => diff.to_s)
  scene.display_message_and_wait(message)

  $bag.remove_item(item.db_symbol, quantity - 1)
  PFM::Text.reset_variables
end