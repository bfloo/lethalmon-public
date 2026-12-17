# Changement de la méthode show_menu_mode_choice pour enlever les attaques/cs qui s'affichent dans le menu d'équipe lorsqu'on
# sélectionne un Pokémon.
module GamePlay
  class Party_Menu

    # Launches the rename process for the currently selected Pokémon in the party.
    #
    # This method performs the following steps:
    # 1. Retrieves the Pokémon at the current selection index.
    # 2. Hides the base UI window text.
    # 3. Opens the Pokémon name input dialog, and upon completion,
    #    updates the Pokémon's given name with the input value.
    # 4. Updates the corresponding team button's data and refreshes its display.
    # 5. Waits for a short duration, updating the UI during the process.
    #
    # @return [void]
    def launch_rename_pokemon
      pokemon = @party[@index]
      @base_ui.hide_win_text
      GamePlay.open_pokemon_name_input(pokemon) { |name_input| pokemon.given_name = name_input.return_name }
      @team_buttons[@index].data = pokemon
      @team_buttons[@index].refresh
      Graphics.wait(4) { update_during_process }
    end

    # Show the choice when party is in mode :menu
    def show_menu_mode_choice
      show_black_frame
      # @type [PFM::Pokemon]
      pokemon = @party[@index]
      choices = PFM::Choice_Helper.new(Yuki::ChoiceWindow::But, true, 999)
      #     unless pokemon.egg?
      #       pokemon.skills_set.each_with_index do |skill, i|
      #         if skill && (skill.map_use > 0 || PFM::SKILL_PROCESS[skill.db_symbol])
      #           choices.register_choice(skill.name, i, on_validate: method(:use_pokemon_skill), color: skill_color)
      #         end
      #       end
      #     end
      choices
      .register_choice(text_get(23, 4), on_validate: method(:launch_summary)) # Summary
      .register_choice(text_get(23, 8), on_validate: method(:action_move_current_pokemon), disable_detect: proc { @party.size <= 1 }) # Move
      unless pokemon.egg?
        choices.register_choice(text_get(23, 213), on_validate: method(:launch_rename_pokemon), disable_detect: proc { pokemon.egg? }) # Rename
        if $game_switches[Yuki::Sw::BT_Party_Menu_Reminder]
          choices.register_choice(ext_text(9009, 0), on_validate: method(:launch_reminder), disable_detect: proc {
            pokemon.remindable_skills == []
            })
        end
          if Yuki::FollowMe.in_lets_go_mode?
            if $storage.lets_go_follower == pokemon
              choices.register_choice(text_get(23, 165), on_validate: method(:deselect_follower)) # Unfollow
            else
              choices.register_choice(text_get(23, 164), on_validate: method(:select_follower)) # Follow
            end
          end
          choices
          .register_choice(text_get(23, 146), on_validate: method(:give_item)) # Give
          .register_choice(text_get(23, 147), on_validate: method(:take_item), disable_detect: method(:current_pokemon_has_no_item)) # Take
      end
        @base_ui.show_win_text(parse_text(23, 30, ::PFM::Text::PKNICK[0] => pokemon.given_name))
        x, y = get_choice_coordinates(choices)
        choice = choices.display_choice(@viewport, x, y, nil, choices, on_update: method(:update_menu_choice))
        @base_ui.hide_win_text if choice == 999
        hide_black_frame
    end
  end
end