# =============================================================================
# 010 Game_Screen Patch.rb
# Stocke l'état des effets overworld dans $game_screen (sauvegardé avec la
# partie) et fait avancer leurs fondus à chaque frame de la Scene_Map.
# =============================================================================
module GameScreenMapEffectsPatch
  # États des effets overworld (initialisé à la volée pour les anciennes sauvegardes)
  # @return [Hash{Symbol => Hash}]
  def map_effects
    @map_effects ||= {}
  end

  # Update every process and picture
  def update
    super
    MapEffects.update_states(map_effects)
  end
end

Game_Screen.prepend(GameScreenMapEffectsPatch)
