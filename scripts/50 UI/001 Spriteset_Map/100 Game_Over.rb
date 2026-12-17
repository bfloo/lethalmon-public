module SpritesetMapGameOverPatch
  def init_or_reload_sprites(*args, **kwargs)
    super
    dispose_game_over
    create_game_over
  end

  def dispose_sprites(*args, **kwargs)
    dispose_game_over
    super
  end

  def update_sprites(*args, **kwargs)
    super
    update_game_over
  end

  def create_game_over
    return unless $game_switches[Yuki::Sw::GameOver]

    @game_over = UI::GameOver.new(@viewport2)
  end

  def dispose_game_over
    return if @game_over.nil?

    @game_over.dispose
    @game_over = nil
  end

  def update_game_over
    # Création
    if $game_switches[Yuki::Sw::GameOver] && @game_over.nil?
      create_game_over
    end

    # Suppression
    if !$game_switches[Yuki::Sw::GameOver] && !@game_over.nil?
      dispose_game_over
    end

    return unless @game_over

    @game_over.update
  end
end

Spriteset_Map.prepend(SpritesetMapGameOverPatch)
