class Game_System
  # Permet de modifié le volume de la musique actuelle
  def bgm_set_volume(volume)
    return unless @playing_bgm
    @playing_bgm.volume = volume
    temporary_bgm_play(@playing_bgm, position: Audio.bgm_position)
  end
end