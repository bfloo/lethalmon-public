module Battle
  class Scene
    module SceneChoiceBossPatch
      # Begin the Pokemon giving procedure
      # @param battler [PFM::PokemonBattler] pokemon that was just caught
      # @param ball [Studio::BallItem]
      def give_pokemon_procedure(battler, ball)
        return auto_sell_pokemon_procedure(battler, ball) if CreatureAutoSell.ball?(ball) && !CreatureAutoSell.exempted?(battler.original)

        creature = catch_start(battler)
        rename_sequence(creature) if $options.catch_rename
        catch_bookkeeping(battler, ball, creature)

        battler.loyalty = 200 if ball&.db_symbol == :friend_ball
        battler.fully_heal if ball&.db_symbol == :heal_ball
        battler.copy_properties_back_to_original
        creature.boss = false
        creature.nb_bars_hp = 0
        creature.boss_effect_db_symbol = nil
        # A caught Pokemon is never swapped by the Randomizer's given Pokemon mode
        creature.keep_species_from_randomizer

        $game_system.map_interpreter.add_pokemon(creature)

        # Stocked
        if $game_switches[Yuki::Sw::SYS_Stored]
          display_message_and_wait(parse_text_with_pokemon(30, 1, creature, '[VAR BOX(0001)]' => $storage.get_box_name($storage.current_box)))
        end
      end

      # Catch-then-instant-sell procedure for auto-sell Pokéballs (see CreatureAutoSell::BALLS)
      # @param battler [PFM::PokemonBattler] pokemon that was just caught
      # @param ball [Studio::BallItem]
      def auto_sell_pokemon_procedure(battler, ball)
        creature = catch_start(battler)
        catch_bookkeeping(battler, ball, creature)
        battler.copy_properties_back_to_original

        CreatureAutoSell.register_capture(creature)
        CreatureAutoSell.collect_held_item(creature)
        price = CreatureAutoSell.sell(creature)

        PFM::Text.set_variable('[POKEMON]', creature.name)
        PFM::Text.set_variable('[PRICE]', price.to_s)
        Audio.se_play("audio/se/purchase_sound")
        display_message_and_wait(ext_text(1, 41))
      end

      # Shared start of every capture: catch jingle & "Pokemon was caught" message
      # @param battler [PFM::PokemonBattler] pokemon that was just caught
      # @return [PFM::Pokemon] the caught creature
      def catch_start(battler)
        $game_system.temporary_bgm_play(@battle_info.defeat_bgm, position: 0)
        $game_system.me_play(Configs.sounds.catch_creature_me)
        message_window.blocking = true
        message_window.wait_input = true

        creature = battler.original
        display_message_and_wait(parse_text(18, 67, PFM::Text::PKNAME[0] => creature.name))
        return creature
      end

      # Shared bookkeeping performed right before the caught Pokemon is handed over (stored or sold)
      # @param battler [PFM::PokemonBattler] pokemon that was just caught
      # @param ball [Studio::BallItem]
      # @param creature [PFM::Pokemon] the caught creature (battler.original)
      def catch_bookkeeping(battler, ball, creature)
        $wild_battle.remove_roaming_pokemon(creature)
        update_pokemon_related_quests(creature)
        update_pokedex_related_infos(creature)
        battler.captured_with = ball.id
      end
    end

    prepend SceneChoiceBossPatch
  end
end
