module PFM
  class Daycare
    # Tell if the Fusion lets the player keep any move of the parents: the moves randomized by the Randomizer are
    # outside the learnset of the species, filtering them would leave nothing to inherit
    # @return [Boolean]
    def self.fusion_moves_unrestricted?
      return PFM.game_state.randomizer.moves.enabled?
    end

    # Fuse two Pokemon: keeps ability/nature from first, best IVs, shiny if either is.
    # Moves are collected but not auto-taught — the player chooses via Move Reminder.
    # @param pokemon_to_keep [PFM::Pokemon]
    # @param pokemon_to_merge [PFM::Pokemon]
    # @return [PFM::Pokemon]
    def fusion(pokemon_to_keep, pokemon_to_merge)
      fused_pokemon = PFM::Pokemon.generate_from_hash(
        id: pokemon_to_keep.db_symbol,
        level: pokemon_to_keep.level,
        form: pokemon_to_keep.form,
        nature: pokemon_to_keep.nature_id,
        shiny: inherit_shiny(pokemon_to_keep, pokemon_to_merge),
        stats: inherit_best_ivs(pokemon_to_keep, pokemon_to_merge),
        bonus: keep_evs(pokemon_to_keep)
      )
      # NB : on ne passe plus ability: ici, voir inherit_ability ci-dessous

      inherit_ability(fused_pokemon, pokemon_to_keep)

      # Vide le moveset par défaut et calcule les moves héritables pour le Move Reminder (mode 4)
      collect_inheritable_moves(fused_pokemon, pokemon_to_keep, pokemon_to_merge)

      return fused_pokemon
    end

    # Permet de vérifier si la fusion des deux Pokémon sélectionné par le joueur et réalisable
    # Pour cela, on regarde les groupes d'oeufs des poké en question
    # @return [Boolean]
    def is_fusion_possible?
      pokemon_to_keep = $actors[$game_variables[110]]
      pokemon_to_merge = $actors[$game_variables[111]]
      male_data, female_data = get_pokemon_data(pokemon_to_merge, pokemon_to_keep)
      common_in_group = (female_data.breed_groups - (female_data.breed_groups - male_data.breed_groups)).uniq
      return check_group_compatibility(common_in_group, male_data, female_data)
    end

    private

    # Recopie l'ability du parent gardé en passant par ability_index + update_ability
    # (le même mécanisme que celui utilisé par ability_capsule/ability_patch), plutôt
    # que par la clé :ability du hash de generate_from_hash qui ne renseigne pas
    # ability_index et stocke visiblement l'ID brut au lieu du db_symbol.
    # On recalcule l'index depuis ability_db_symbol plutôt que de copier
    # pokemon_to_keep.ability_index tel quel, au cas où celui-ci serait lui-même
    # nil (ex: pokemon_to_keep vient d'une fusion précédente ou d'un don explicite).
    # @param fused_pokemon [PFM::Pokemon]
    # @param pokemon_to_keep [PFM::Pokemon]
    def inherit_ability(fused_pokemon, pokemon_to_keep)
      index = fused_pokemon.data.abilities.index(pokemon_to_keep.ability_db_symbol) || 0
      fused_pokemon.ability_index = index
      fused_pokemon.update_ability
    end

    # Compute the average level between two Pokemon (rounded)
    # @param pokemon_to_keep [PFM::Pokemon]
    # @param pokemon_to_merge [PFM::Pokemon]
    # @return [Integer]
    def compute_average_level(pokemon_to_keep, pokemon_to_merge)
      keep_level = pokemon_to_keep.level
      merge_level = pokemon_to_merge.level
      return ((keep_level + merge_level) / 2.0).round
    end

    # EVs conservés du premier parent, dans l'ordre attendu par generate_from_hash : [hp, atk, dfe, spd, ats, dfs]
    # @param pokemon_to_keep [PFM::Pokemon]
    # @return [Array<Integer>]
    def keep_evs(pokemon_to_keep)
      [pokemon_to_keep.ev_hp, pokemon_to_keep.ev_atk, pokemon_to_keep.ev_dfe, pokemon_to_keep.ev_spd, pokemon_to_keep.ev_ats, pokemon_to_keep.ev_dfs]
    end

    # Meilleur IV de chaque stat entre les deux parents
    # @param pokemon_to_keep [PFM::Pokemon]
    # @param pokemon_to_merge [PFM::Pokemon]
    # @return [Array<Integer>]
    def inherit_best_ivs(pokemon_to_keep, pokemon_to_merge)
      [
        [pokemon_to_keep.iv_hp, pokemon_to_merge.iv_hp].max,
        [pokemon_to_keep.iv_atk, pokemon_to_merge.iv_atk].max,
        [pokemon_to_keep.iv_dfe, pokemon_to_merge.iv_dfe].max,
        [pokemon_to_keep.iv_spd, pokemon_to_merge.iv_spd].max,
        [pokemon_to_keep.iv_ats, pokemon_to_merge.iv_ats].max,
        [pokemon_to_keep.iv_dfs, pokemon_to_merge.iv_dfs].max
      ]
    end

    # Shiny si au moins un des deux parents l'est
    # @param pokemon_to_keep [PFM::Pokemon]
    # @param pokemon_to_merge [PFM::Pokemon]
    # @return [Boolean]
    def inherit_shiny(pokemon_to_keep, pokemon_to_merge)
      pokemon_to_keep.shiny || pokemon_to_merge.shiny
    end

    # Collect all moves from both parents that the baby species can learn.
    # Clears the baby's moveset so the player chooses all moves from scratch.
    # Stores them in @fusion_moves for the mode 4 Move Reminder
    # and in @skill_learnt for general move history.
    # @param pokemon [PFM::Pokemon]
    # @param pokemon_to_keep [PFM::Pokemon]
    # @param pokemon_to_merge [PFM::Pokemon]
    # @return [Array<Symbol>]
    def collect_inheritable_moves(pokemon, pokemon_to_keep, pokemon_to_merge)
      parent_moves = collect_parent_moves(pokemon_to_keep, pokemon_to_merge)
      inherited_moves = filter_learnable_moves(pokemon, parent_moves)

      pokemon.skills_set.clear

      inherited_moves.each do |inherited_move|
        next if pokemon.skill_learnt.include?(inherited_move)

        pokemon.skill_learnt << inherited_move
      end

      pokemon.fusion_moves = inherited_moves
      return inherited_moves
    end

    # Collect all unique moves currently known by both parents
    # @param pokemon_to_keep [PFM::Pokemon]
    # @param pokemon_to_merge [PFM::Pokemon]
    # @return [Array<Symbol>]
    def collect_parent_moves(pokemon_to_keep, pokemon_to_merge)
      parent_moves = []

      pokemon_to_keep.skills_set.each do |skill|
        next unless skill

        parent_moves << skill.db_symbol
      end

      pokemon_to_merge.skills_set.each do |skill|
        next unless skill

        parent_moves << skill.db_symbol
      end

      parent_moves.uniq!
      return parent_moves
    end

    # Filter parent moves to keep only those the baby species can learn (all of them when the moves are randomized,
    # see Daycare.fusion_moves_unrestricted?)
    # @param pokemon [PFM::Pokemon]
    # @param parent_moves [Array<Symbol>]
    # @return [Array<Symbol>]
    def filter_learnable_moves(pokemon, parent_moves)
      return parent_moves.dup if Daycare.fusion_moves_unrestricted?

      baby_learnable_moves = pokemon.data.move_set.map(&:move)

      result = []
      parent_moves.each do |parent_move|
        next unless baby_learnable_moves.include?(parent_move)

        result << parent_move
      end
      return result
    end
  end
end
