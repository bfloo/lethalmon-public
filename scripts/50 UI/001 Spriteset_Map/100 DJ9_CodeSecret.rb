module SpritesetMapCodeSecret
  def init_or_reload_sprites
    super
    create_code_secret
  end

  def update_sprites
    super
    update_code_secret
  end

  def dispose_sprites
    dispose_code_secret
    super
  end

  def create_code_secret
    return unless $game_switches[Yuki::Sw::DJ9_CodeSecret]
    @code_secret = UI::CodeSecret.new(@viewport2)
  end

  def dispose_code_secret
    return unless @code_secret
    @code_secret.dispose
    @code_secret = nil
  end

  def update_code_secret
    if $game_switches[Yuki::Sw::DJ9_CodeSecret] && !@code_secret
      create_code_secret
    end

    if !$game_switches[Yuki::Sw::DJ9_CodeSecret] && @code_secret
      dispose_code_secret
    end

    @code_secret&.update
  end
end

Spriteset_Map.prepend(SpritesetMapCodeSecret)
