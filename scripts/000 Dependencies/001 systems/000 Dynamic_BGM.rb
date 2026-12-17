module DynamicBGM
  # map_id => tableau de [AudioFile_ou_:default, pourcentage, switch_id_ou_nil]
  # switch_id : numéro du $game_switches, nil = toujours disponible
  ALTERNATIVES = {
    # Exemple map 5 :
    #   - BGM par défaut : 70%, toujours dispo
    #   - theme_alt_1    : 30%, dispo seulement si switch 10 ON
    #   - theme_alt_2    : 20%, toujours dispo
     24 => [
       [:default, 60, nil],
       [RPG::AudioFile.new('Between the Doors P3R ver', 100, 100), 40, 140 ],
       [RPG::AudioFile.new('Days of Sisters (p5)', 100, 100), 40, 141]
     ]
  }

  def current_bgm
    return super if $game_player.cycling?

    entries = ALTERNATIVES[@map_id]
    return super unless entries

    # Filtrage des entrées dont le switch est actif (ou sans condition)
    active = entries.select do |_bgm, _chance, switch_id|
      switch_id.nil? || $game_switches[switch_id]
    end

    return super if active.empty?

    # Normalisation des poids pour que le tirage soit toujours à 100%
    total = active.sum { |_, chance, _| chance }
    roll  = rand(total)
    cursor = 0

    active.each do |bgm, chance, _|
      cursor += chance
      if roll < cursor
        return bgm == :default ? super : bgm
      end
    end

    super
  end
end

Game_Map.prepend(DynamicBGM)