module SpritesetMapStepsCount
  def init_or_reload_sprites
    super
    refresh_steps_count
  end

  def update_sprites
    super
    refresh_steps_count
    @map_steps&.update
  end

  def dispose_sprites
    dispose_steps_count
    super
  end

  # Recrée/supprime l'UI selon l'état actuel
  def refresh_steps_count
    in_dungeon = (PFM.game_state.is_dungeon_finished == false)

    # Si le joueur est en donjon et qu'aucune UI n'existe -> on la crée
    if in_dungeon
      create_steps_count if @map_steps.nil?
    else
      dispose_steps_count if @map_steps
    end
  end

  # Création du compteur de pas
  def create_steps_count
    return unless PFM.game_state.is_dungeon_finished == false
    @map_steps = UI::StepsCount.new(@viewport2, PFM.game_state.dungeon_steps)
  end

  # Suppression du compteur
  def dispose_steps_count
    @map_steps&.dispose
    @map_steps = nil
  end
end

Spriteset_Map.prepend(SpritesetMapStepsCount)
