module Battle
  module AI
    # Patch qui donne à l'IA la notion de "ce move tue la cible ce tour-ci"
    module KoAwareness
      # Score donné à une attaque qui tue à coup sûr.
      # Doit être plus gros que tout ce que peut donner un heal item (max 2.0).
      # Pondéré ensuite par la précision du move : entre deux moves qui tuent,
      # l'IA préfère le plus fiable, et un move très imprécis (50%) retombe
      # au niveau des scores normaux
      KO_BONUS = 5.0

      # Si l'IA n'est pas sûre d'agir avant la cible, on garde quand même
      # un score élevé, mais un peu moins pour rester prudent
      KO_UNCERTAIN_FACTOR = 0.6

      private

      # Surcharge du calcul d'heuristique d'un move.
      # On laisse d'abord le calcul normal se faire (super), et seulement
      # SI le move tue la cible, on remplace le score par notre bonus KO.
      def move_heuristic(move, user, target)
        heuristic = super

        return heuristic if move.status? || target.dead?
        return heuristic unless @can_see_power
        # Un move à charge ne tue pas "ce tour-ci" : la cible a un tour gratuit entre-temps
        return heuristic if move.is_a?(Move::TwoTurnBase)
        # Le coup tuerait le Clone, pas le Pokémon (même condition que Move#damages)
        return heuristic if target.effects.has?(:substitute) && !user.has_ability?(:infiltrator) && !move.authentic?

        return heuristic if expected_damage_ratio(move, user, target) < 1.0

        accuracy_factor = move.accuracy <= 0 ? 1.0 : move.accuracy / 100.0
        return KO_BONUS * accuracy_factor * (acts_before?(user, target, move) ? 1.0 : KO_UNCERTAIN_FACTOR)
      end

      # "Aperçu" des dégâts sans toucher à rien de réel (pas de dé lancé,
      # pas de compteur incrémenté). On utilise le pire tirage possible (85%)
      # pour ne déclencher le bonus que sur un KO garanti, jamais sur un coup de chance.
      # @return [Float] dégâts prévus / HP max de la cible (>= 1.0 = ça tue)
      def expected_damage_ratio(move, user, target)
        return 0.0 if move.status?

        logic = @scene.logic
        logic.simulating_move_choice = true
        begin
          # critical_hit? garde la valeur du dernier usage réel du move : on repart de faux
          # pour que les modificateurs de stats ne simulent pas un coup critique
          # (@critical est réassigné au début de chaque vrai Move#damages)
          move.instance_variable_set(:@critical, false)
          # calc_type_n_multiplier multiplies onto @effectiveness instead of resetting it (that's
          # normally damages' job) - without this, repeated previews on the same move keep compounding
          # the previous evaluation's effectiveness instead of starting fresh.
          move.instance_variable_set(:@effectiveness, 1)
          damage = user.level * 2 / 5 + 2
          damage = (damage * move.send(:calc_base_power, user, target)).floor
          damage = (damage * move.send(:calc_sp_atk, user, target)).floor / 50
          damage = (damage / move.send(:calc_sp_def, user, target)).floor
          damage = (damage * move.send(:calc_mod1, user, target)).floor + 2
          # Pas de calc_ch ici : on ignore le critique, on ne veut pas
          # compter sur un coup de chance pour valider le KO
          damage = (damage * mod2_without_side_effect(move, user, target)).floor
          damage = damage * Move::R_RANGE.min / 100 # pire tirage (85), sans consommer le vrai RNG

          types = move.send(:definitive_types, user, target)
          damage = (damage * move.send(:calc_stab, user, types)).floor
          damage = (damage * move.send(:calc_type_n_multiplier, target, :type1, types)).floor
          damage = (damage * move.send(:calc_type_n_multiplier, target, :type2, types)).floor
          damage = (damage * move.send(:calc_type_n_multiplier, target, :type3, types)).floor
          damage = (damage * move.send(:calc_mod3, user, target)).floor

          return damage.to_f / target.hp
        ensure
          logic.simulating_move_choice = false
        end
      end

      # Même calcul que Move#calc_mod2, mais sans l'appel à update_use_count
      # (c'est lui qui fait monter le compteur de Fury Cutter / Echoed Voice)
      def mod2_without_side_effect(move, user, target)
        result = 1
        @scene.logic.each_effects(user, target) { |e| result *= e.mod2_multiplier(user, target, move) }
        return result
      end

      # Est-ce que `user` agit avant `target` ce tour-ci (priorité puis vitesse) ?
      def acts_before?(user, target, move)
        user_priority = move.priority(user)
        return true if user_priority > 0
        return false if user_priority < 0

        return trick_room_active? ? user.spd_basis <= target.spd_basis : user.spd_basis >= target.spd_basis
      end

      def trick_room_active?
        return @scene.logic.terrain_effects.has?(:trick_room)
      end
    end
  end
end

Battle::AI::Base.prepend(Battle::AI::KoAwareness)