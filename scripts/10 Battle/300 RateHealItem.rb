PFM::ItemDescriptor.define_on_creature_use(Studio::RateHealItem) do |item, creature, scene|
  original_hp = creature.hp
  heal_amount = (creature.max_hp * Studio::RateHealItem.from(item).hp_rate).to_i
  missing_hp = creature.max_hp - creature.hp
  heal_amount = [heal_amount, missing_hp].min
  creature.hp += heal_amount
  creature.loyalty -= Studio::HealingItem.from(item).loyalty_malus
  diff = creature.hp - original_hp
  message = parse_text(22, 109, PFM::Text::PKNICK[0] => creature.given_name, PFM::Text::NUM3[1] => diff.to_s)
  scene.display_message_and_wait(message)
end

PFM::ItemDescriptor.define_on_creature_battler_use(Studio::RateHealItem) do |item, creature, scene|
  battle_item = Studio::RateHealItem.from(item)
  creature.loyalty -= battle_item.loyalty_malus
  heal_amount = (creature.max_hp * battle_item.hp_rate).to_i
  missing_hp = creature.max_hp - creature.hp
  heal_amount = [heal_amount, missing_hp].min
  scene.logic.damage_handler.heal(creature, heal_amount, test_heal_block: false)
end

PFM::ItemDescriptor.define_on_creature_use(Studio::StatusRateHealItem) do |item, creature, scene|
  original_hp = creature.hp
  heal_item = Studio::StatusRateHealItem.from(item)
  heal_amount = (creature.max_hp * heal_item.hp_rate).to_i.clamp(1, Float::INFINITY)
  missing_hp = creature.max_hp - creature.hp
  heal_amount = [heal_amount, missing_hp].min
  creature.hp += heal_amount
  creature.loyalty -= heal_item.loyalty_malus
  diff = creature.hp - original_hp
  if diff > 0
    message = parse_text(22, 109, PFM::Text::PKNICK[0] => creature.given_name, PFM::Text::NUM3[1] => diff.to_s)
    scene.display_message_and_wait(message)
  end
  status = creature.status
  if status != 0 && heal_item.status_id_list.include?(status)
    creature.status = 0
    message = parse_text(22, PFM::ItemDescriptor::BagStatesHeal[status], PFM::Text::PKNICK[0] => creature.given_name)
    scene.display_message_and_wait(message)
  end
end

PFM::ItemDescriptor.define_on_creature_battler_use(Studio::StatusRateHealItem) do |item, creature, scene|
  battle_item = Studio::StatusRateHealItem.from(item)
  creature.loyalty -= battle_item.loyalty_malus
  was_dead = creature.dead?
  heal_amount = (creature.max_hp * battle_item.hp_rate).to_i.clamp(1, Float::INFINITY)
  missing_hp = creature.max_hp - creature.hp
  heal_amount = [heal_amount, missing_hp].min
  scene.logic.damage_handler.heal(creature, heal_amount, test_heal_block: false)
  if was_dead && creature.position >= 0 && creature.position < scene.battle_info.vs_type
    scene.visual.battler_sprite(creature.bank, creature.position).go_in
    scene.visual.show_info_bar(creature)
  end
  scene.logic.status_change_handler.status_change(:cure, creature) if battle_item.status_id_list.include?(creature.status)
  if battle_item.status_list.include?(:confusion) && creature.confused?
    scene.logic.status_change_handler.status_change(:confuse_cure, creature, message_overwrite: 351)
  end
end