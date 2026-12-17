module Battle
  class Visual
    # Oublie la mémoire de choix (racine + slot d'attaque) d'un Pokémon qui
    # quitte le terrain : voir Battle::Logic::SwitchHandler::ChoiceMemoryReset
    # ci-dessous pour le déclencheur.
    # @param pokemon [PFM::PokemonBattler]
    def forget_choice_memory(pokemon)
      @player_choice_ui&.forget_root_choice(pokemon)
      @skill_choice_ui&.forget_move_choice(pokemon)
    end
  end

  class Logic
    class SwitchHandler
      # Un Pokémon qui switch out ne doit pas faire hériter le Pokémon qui
      # reviendra plus tard à sa place de ses choix d'avant : sans ça, spammer A
      # après un aller-retour de switch rejoue l'attaque d'avant le switch, ce
      # qui peut ne plus du tout correspondre à la situation actuelle.
      module ChoiceMemoryReset
        # Perform the switch between two Pokemon
        # @param who [PFM::PokemonBattler] Pokemon who is switched out
        # @param with [PFM::PokemonBattler, nil] Pokemon who is switched in
        def execute_switch_events(who, with)
          result = super
          forget_choice_memory(who) if who != with

          return result
        end

        private

        # @param pokemon [PFM::PokemonBattler]
        def forget_choice_memory(pokemon)
          logic.last_chosen_targets.delete_if { |(launcher, _move_db_symbol), _target| launcher == pokemon }
          scene.visual.forget_choice_memory(pokemon)
        end
      end

      prepend ChoiceMemoryReset
    end
  end
end
