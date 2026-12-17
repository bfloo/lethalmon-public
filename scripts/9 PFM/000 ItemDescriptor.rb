module PFM
  # Module that help item to be used by returning an "extend_data" that every interface can understand
  #   Structure of the extend_data returned
  #     no_effect: opt Boolean # The item has no effect
  #     chen: opt Boolean # The stalker also called Prof. CHEN that tells you the item cannot be used there
  #     open_party: opt Boolean # If the item require the Party menu to be opened in selection mode
  #     on_creature_choice: opt Proc # The proc to check when the player select a Pokemon(parameter) (return a value usefull to the interface)
  #     on_creature_use: opt Proc # The proc executed on a Pokemon(parameter) when the item is used
  #     open_skill: opt Boolean # If the item require the Skill selection interface to be open
  #     open_skill_learn: opt Integer # ID of the skill to learn if the item require to Open the Skill learn interface
  #     on_skill_choice: opt Proc # Proc to call to validate the choice of the skill(parameter)
  #     on_skill_use: opt Proc # Proc to call when a skill(parameter) is validated and chosen
  #     on_use: opt Proc # The proc to call when the item is used.
  #     action_to_push: opt Proc # The proc to call to push the specific action when the item is used in battle
  #     stone_evolve: opt Boolean # If a Pokemon evolve by stone
  #     use_before_telling: opt Boolean # If :on_use proc is called before telling the item is used
  #     skill_message_id: opt Integer # ID of the message to show in the win_text in the Summary
  #
  # @author Nuri Yuri
  module ItemDescriptor
    # Wrapper to make the item description more usefull
    define_on_creature_usability(:ability_capsule) do |_item, creature|
      next false if creature.egg?
      next false if creature.ability_index.nil?
      next false if %i[zygarde].include?(creature.db_symbol)
      next false if creature.db_symbol == :rockruff && creature.ability_db_symbol == :own_tempo
      next false if creature.data.abilities[0] == creature.data.abilities[1]
      next false if creature.ability_db_symbol == creature.data.abilities.last

      next true
    end

    define_on_creature_usability(:ability_patch) do |_item, creature|
      next false if creature.egg?
      next false if creature.ability_index.nil?

      abilities = creature.data.abilities
      next false if abilities[0..1].all? { |ability| ability == abilities[2] }

      next true
    end
  end
end