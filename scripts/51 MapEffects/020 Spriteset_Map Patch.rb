# =============================================================================
# 020 Spriteset_Map Patch.rb
# Affiche les effets overworld sur le viewport de la map (@viewport1), donc
# soumis à la teinte jour/nuit comme le reste du décor.
# Les objets graphiques sont synchronisés à chaque frame avec $game_screen.map_effects.
# =============================================================================
module SpritesetMapEffectsPatch
  private

  # Changement de map : on repart d'effets neufs (pré-remplis) sur la nouvelle caméra
  def init_or_reload_sprites(*args, **kwargs)
    super
    dispose_map_effects
  end

  def dispose_sprites(*args, **kwargs)
    dispose_map_effects
    super
  end

  def update_sprites(*args, **kwargs)
    super
    update_map_effects
  end

  # Crée, met à jour et libère les effets selon leur état
  def update_map_effects
    @map_effects ||= {}
    MapEffects.states.each do |symbol, state|
      next unless MapEffects.on_current_map?(state) # effet d'une autre map, en cours de retrait

      effect = @map_effects[symbol]
      next if effect && effect.state.equal?(state) && effect.generation == state[:generation]

      # Nouvel effet, relancé après un arrêt complet, ou paramètres modifiés
      effect&.dispose
      if (new_effect = MapEffects.create(symbol, @viewport1, state))
        @map_effects[symbol] = new_effect
      else
        @map_effects.delete(symbol)
      end
    end
    @map_effects.delete_if do |_symbol, effect|
      effect.update
      next false if effect.alive?

      effect.dispose
      next true
    end
  end

  # Libère tous les effets affichés
  def dispose_map_effects
    @map_effects&.each_value(&:dispose)
    @map_effects = {}
  end
end

Spriteset_Map.prepend(SpritesetMapEffectsPatch)
