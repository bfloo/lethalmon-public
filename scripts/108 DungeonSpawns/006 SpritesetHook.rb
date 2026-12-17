# Ajout et retrait des sprites d'events créés en cours de route
module SpritesetMapRuntimeEvents
  # Crée le sprite et la particule de la case (comme init_characters)
  # @param event [Game_Event]
  def add_event_sprite(event)
    return unless @character_sprites && event.can_be_shown?

    @character_sprites.push(Sprite_Character.new(@viewport1, event))
    event.particle_push
  end

  # @param event [Game_Event]
  def remove_event_sprite(event)
    sprite = @character_sprites&.find { |character_sprite| character_sprite.character.equal?(event) }
    return unless sprite

    @character_sprites.delete(sprite)
    sprite.dispose
  end
end

Spriteset_Map.prepend(SpritesetMapRuntimeEvents)
