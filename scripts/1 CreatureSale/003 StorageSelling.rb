module GamePlay
  class PokemonStorage

    def display_money_made
      # Money made = Money now - Money before selling
      $game_variables[202] = PFM.game_state.money - $game_variables[201]
      display_message_and_wait(parse_text(33, 103, PFM::Text::NUM3[0] => $game_variables[202].to_s))
    end

    def sell_pokemon(creature)
      $game_variables[201] = PFM.game_state.money
      creatures = Array(creature)

      # Preliminary check: if ONE is not saleable, everything is canceled
      non_sellable = creatures.reject { |p| Interpreter.can_sell_pokemon?(p) }
      holding_item = creatures.select { |p| p.item_hold != 0 }
      cherish_ball = creatures.select { |p| p.captured_with == 16}

      if holding_item.any?
        display_message(ext_text(42, 30)) # message "retire l'objet tenu avant de vendre"
        return false
      end

      if non_sellable.any?
        display_message(ext_text(42, 29))
        return false
      end

      if cherish_ball.any?
        display_message(ext_text(42, 29))
        return false
      end

      creatures.each do |pokemon|
        $game_variables[943] += 1
        Interpreter.sell_poke_increment_honnor

        PriceCreatures.sale_creature_in_pc(pokemon)
        PFM.game_state.add_money($game_variables[994])

        if pokemon.captured_as != pokemon.db_symbol && pokemon.sold != true
          $game_variables[953] += 1
        end

        pokemon.sold = true
      end

      return true
    end

    # "<Pokemon> a été vendu." with the name of the Pokemon actually sold.
    # The name is passed explicitly: PFM::Text applies its global variables before the Pokemon
    # argument, and some events and map messages (poison, Dig, Waterfall, Rock Climb, Daycare...)
    # leave [VAR PKNICK(0000)] set to another Pokemon until the next battle.
    # @param pokemon [PFM::Pokemon]
    # @return [String]
    def sold_message(pokemon)
      return parse_text_with_pokemon(33, 102, pokemon, PFM::Text::PKNICK[0] => pokemon.given_name)
    end

    # Release a Pokemon
    def release_pokemon
      return display_message(text_get(33, 108)) if @current_pokemon.db_symbol == :kyurem && @current_pokemon.absofusionned?

      name = @current_pokemon.given_name
      choices = PFM::Choice_Helper.new(Yuki::ChoiceWindow::But, true, 0)
      choices
        .register_choice(send(*RELEASE_POKEMON_CHOICES[0]))
        .register_choice(send(*RELEASE_POKEMON_CHOICES[1]))
      @base_ui.show_win_text(format(send(*RELEASE_POKEMON_MESSAGE1), name: name))
      choice = choices.display_choice(@viewport, *choice_coordinates(choices), nil, on_update: method(:update_graphics), align_right: true)
      @base_ui.hide_win_text
      if choice == 1
        if sell_pokemon(@current_pokemon)
          display_message(sold_message(@current_pokemon))
          @selection.release_selected_pokemon
          refresh
          display_money_made
        else
          # cancel
        end
      end
    end

    # Release the selected Pokemon
    def release_selected_pokemon
      choices = PFM::Choice_Helper.new(Yuki::ChoiceWindow::But, true, 0)
      choices
        .register_choice(send(*RELEASE_POKEMON_CHOICES[0]))
        .register_choice(send(*RELEASE_POKEMON_CHOICES[1]))
      @base_ui.show_win_text(format(send(*RELEASE_SELECTED_POKEMON_MESSAGE), count: @current_pokemons.size))
      choice = choices.display_choice(@viewport, *choice_coordinates(choices), nil, on_update: method(:update_graphics), align_right: true)
      @base_ui.hide_win_text
      if choice == 1
        if sell_pokemon(@current_pokemons)
          @selection.release_selected_pokemon
          refresh
          display_money_made
        else
          # cancel
        end
      end
    end
  end
end