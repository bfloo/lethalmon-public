module PFM
  class GameState
    # Ajoute au `add_pokemon` du moteur le compteur de captures et la possibilité
    # d'échanger un membre de l'équipe plutôt que de ranger d'office en boîte.
    # La place est libérée avant `super`, qui fait le reste.
    module AddPokemonPatch
      # Add a Pokemon to the party (also update the Pokedex Informations)
      # @param pkmn [PFM::Pokemon]
      # @return [Boolean, Integer] Box index if stored in a box, false if failed, true if stored in the Party
      def add_pokemon(pkmn)
        $game_variables[Yuki::Var::Caught_Pokemon] += 1

        index = full? ? free_party_slot(pkmn) : nil
        result = super
        @actors.insert(index, @actors.pop) if index && result == true
        mark_shiny_form(pkmn)

        return result
      end

      private

      # Le moteur enregistre la capture sans connaître la shininess de l'individu.
      # @param pkmn [PFM::Pokemon]
      def mark_shiny_form(pkmn)
        return if pkmn.egg? || !pkmn.shiny?

        @pokedex.mark_shiny_caught(pkmn.db_symbol, pkmn.form)
      end

      # Propose au joueur de ranger un membre de l'équipe pour faire de la place.
      # @param pkmn [PFM::Pokemon]
      # @return [Integer, nil] l'index libéré, nil si l'équipe reste pleine
      def free_party_slot(pkmn)
        return nil unless swap_offer_available?
        return nil unless swap_accepted?(pkmn)

        index = ask_party_slot
        return nil if no_selection?(index)

        store_party_member(index)
      end

      # @return [Boolean] vrai si une scène peut afficher le dialogue d'échange
      def swap_offer_available?
        return false unless $options.toggled_manually_pc

        return $scene.respond_to?(:message_window) && !$scene.message_window.nil?
      end

      # @param pkmn [PFM::Pokemon]
      # @return [Boolean] vrai si le joueur préfère échanger plutôt que ranger en boîte
      def swap_accepted?(pkmn)
        choice = $scene.display_message_and_wait(
          parse_text(30, 2, '[VAR PKNICK(0000)]' => pkmn.given_name),
          0, text_get(25, 20), text_get(25, 21)
        )

        return choice == 0
      end

      # Ouvre le menu d'équipe et rend l'index choisi.
      # @return [Integer, nil]
      def ask_party_slot
        block = proc { |scene| $game_variables[Yuki::Var::Party_Menu_Sel] = scene.return_data }
        GamePlay.open_party_menu_to_select_pokemon(build_display_party, &block)

        return $game_variables[Yuki::Var::Party_Menu_Sel]
      end

      # Range en boîte le membre choisi et libère sa place dans l'équipe.
      # @param index [Integer]
      # @return [Integer, nil] l'index libéré, nil si le rangement a échoué
      def store_party_member(index)
        member = @actors[index]
        return nil unless member

        revert_battle_state_if_battler(member)
        $scene.display_message_and_wait(
          parse_text(30, 1, '[VAR PKNICK(0000)]' => member.given_name,
                            '[VAR BOX(0001)]' => $storage.get_box_name($storage.current_box))
        )
        return nil unless @storage.store(member)

        @actors.delete_at(index)
        return index
      end

      # Copie d'affichage de l'équipe portant l'état de combat à jour, pour que le
      # menu ouvert pendant une capture reflète le combat en cours.
      # @return [Array<PFM::Pokemon>]
      def build_display_party
        return @actors unless $scene.is_a?(Battle::Scene)

        battlers = $scene.logic.all_battlers.select(&:from_party?)
        return @actors.map do |pokemon|
          clone = pokemon.clone
          battler = battlers.find { |candidate| candidate.original == pokemon }
          sync_battler_properties(clone, battler) if battler
          next clone
        end
      end

      # Recopie sur un clone les propriétés portées par le battler correspondant.
      # @param clone [PFM::Pokemon]
      # @param battler [PFM::PokemonBattler]
      def sync_battler_properties(clone, battler)
        PFM::PokemonBattler::BACK_PROPERTIES.each do |property|
          clone.instance_variable_set(property, real_battler_property(battler, property))
        end
      end

      # Instantanés où le battler garde son identité réelle pendant qu'Illusion
      # (Zoroark) ou Morphing (Ditto) lui fait porter @id/@form/@gender… d'un autre.
      # L'illusion d'abord : posée à l'entrée, son instantané est le plus ancien.
      IDENTITY_SNAPSHOTS = [
        [:@properties_before_illusion, PFM::PokemonBattler::ILLUSION_COPIED_PROPERTIES],
        [:@properties_before_transform, PFM::PokemonBattler::TRANSFORM_COPIED_PROPERTIES]
      ].freeze

      # Valeur réelle d'une propriété du battler, hors déguisement : sans ça le
      # menu d'équipe ouvert à la capture affiche Zoroark sous l'apparence du
      # dernier membre de l'équipe (celui qu'Illusion imite).
      # @param battler [PFM::PokemonBattler]
      # @param property [Symbol]
      # @return [Object]
      def real_battler_property(battler, property)
        IDENTITY_SNAPSHOTS.each do |snapshot_ivar, properties|
          snapshot = battler.instance_variable_get(snapshot_ivar)
          index = properties.index(property)
          return snapshot[index] if snapshot && index
        end

        return battler.instance_variable_get(property)
      end

      # Rétablit l'état hors combat d'un membre avant son rangement, comme la fin
      # de combat l'aurait fait (BattleEndHandler#handle_form_recalibration).
      # Une fois retiré de l'équipe, le battler n'est plus `from_party?` : la
      # recalibration de fin de combat le saute, alors que
      # `copy_properties_back_to_original` recopie quand même sa forme de combat,
      # ses PV et son statut vers l'objet rangé en boîte (Eiscue sans glaçon,
      # Aegislash lame, méga…). Corriger le battler et non `pkmn` : c'est lui qui
      # est recopié en dernier vers l'original à la fin du combat.
      # @param pkmn [PFM::Pokemon]
      def revert_battle_state_if_battler(pkmn)
        return unless $scene.is_a?(Battle::Scene)

        battler = $scene.logic.all_battlers.find { |b| b.from_party? && b.original.equal?(pkmn) }
        return unless battler

        battler.unmega_evolve
        battler.unprimal_evolve
        battler.form_calibrate
        battler.fully_heal if PFM::Storage::HEAL_AND_CURE_POKEMON
      end

      # @param index [Integer, nil]
      # @return [Boolean] vrai quand le joueur a annulé
      def no_selection?(index)
        return index.nil? || index == -1
      end
    end

    prepend AddPokemonPatch
  end
end
