class Interpreter
  # Coût d'un saut dans le vide, en pas de donjon (converti en temps quand le timer de donjon tourne)
  VOID_JUMP_STEP_COST = 5

  # Gère le saut du joueur dans le vide selon certaines conditions
  def void_jump
    return on_void_jump_failure if $game_switches[Yuki::Sw::VoidJumpOFF]
    return on_void_jump_failure unless can_void_jump?
    return on_void_jump_failure unless PFM.game_state.dungeon_steps_affordable?(VOID_JUMP_STEP_COST)

    offset = find_offset_for_direction
    return on_void_jump_failure unless offset

    x, y = coordinate_with_offset(offset)
    return on_void_jump_failure if gm.system_tag_here?(x, y, GameData::SystemTags::TPond)
    return on_void_jump_failure if gm.system_tag_here?(x, y, GameData::SystemTags::TSea)
    return on_void_jump_failure if gm.system_tag_here?(x, y, GameData::SystemTags::RapidsD)
    return on_void_jump_failure if gm.system_tag_here?(x, y, GameData::SystemTags::RapidsL)
    return on_void_jump_failure if gm.system_tag_here?(x, y, GameData::SystemTags::RapidsR)
    return on_void_jump_failure if gm.system_tag_here?(x, y, GameData::SystemTags::RapidsU)

    PFM.game_state.charge_dungeon_steps(VOID_JUMP_STEP_COST)
    gp.moveto(x, y)
  end

  private

  # Renvoie les tags système représentant de l'eau
  # @return [Integer]
  def water_tags
    return GameData::SystemTags::TPond || GameData::SystemTags::TSea
  end

  def bridge_tags
    return GameData::SystemTags::BridgeRL || GameData::SystemTags::BridgeUD
  end

  # Vérifie si un saut est possible depuis la position actuelle
  # @return [Boolean]
  def can_void_jump?
    return false if gm.system_tag_here?(gp.x, gp.y, GameData::SystemTags::TPond)
    return false if gm.system_tag_here?(gp.x, gp.y, GameData::SystemTags::TSea)
    return false if gm.system_tag_here?(gp.x, gp.y, GameData::SystemTags::BridgeRL)
    return false if gm.system_tag_here?(gp.x, gp.y, GameData::SystemTags::BridgeUD)
    return false if gp.z != 1
    return true
  end

  # Détermine le meilleur offset (distance) pour effectuer un saut
  # dans la direction actuelle, en fonction de la passabilité.
  #
  # @return [Integer, nil] l'offset retenu ou nil si aucun n'est valide
  def find_offset_for_direction
    offsets = case gp.direction
              when 4, 8 then [-2, -3, -4]
              when 2, 6 then [2, 3, 4]
              else []
              end

    offsets.select! do |offset|
      x, y = coordinate_with_offset(offset)
      next false unless gm.passable?(x, y, gp.direction)
      next false unless gp.event_passable_check?(x, y, gp.z, gm)

      next true
    end

    return [4, 8].include?(gp.direction) ? offsets.min : offsets.max
  end

  # Calcule les coordonnées cibles en fonction de l'offset et de la direction.
  # @param offset [Integer] l'offset à appliquer
  # @return [Array<Integer>] les coordonnées [x, y] résultantes
  def coordinate_with_offset(offset)
    case gp.direction
    when 2, 8 then [gp.x, gp.y + offset]
    when 4, 6 then [gp.x + offset, gp.y]
    end
  end

  # Gère les effets à déclencher quand un saut dans le vide échoue
  def on_void_jump_failure
    log_error('Saut impossible.')
    Audio.se_play('audio/se/error_se')
    $scene.display_message(ext_text(24,26))
  end
end
