module SpritesetMapEnigmeDoorsPatch
  def init_or_reload_sprites(*args, **kwargs)
    super
    dispose_enigme
    create_enigme
  end

  def dispose_sprites(*args, **kwargs)
    dispose_enigme
    super
  end

  def update_sprites(*args, **kwargs)
    super
    update_enigme
  end

  def create_enigme
    return unless $game_switches[Yuki::Sw::DJ19_EnigmeDoors]

    @enigme_doors = UI::EnigmeDoors.new(@viewport2)
  end

  def dispose_enigme
    return if @enigme_doors.nil?

    @enigme_doors.dispose
    @enigme_doors = nil
  end

  def update_enigme
    if $game_switches[Yuki::Sw::DJ19_EnigmeDoors] && @enigme_doors.nil?
      create_enigme
    end

    if !$game_switches[Yuki::Sw::DJ19_EnigmeDoors] && !@enigme_doors.nil?
      dispose_enigme
    end

    return unless @enigme_doors

    @enigme_doors.update
  end
end

Spriteset_Map.prepend(SpritesetMapEnigmeDoorsPatch)
