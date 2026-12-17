class Scene_Title
  def action_a
    case @title_controls.index
    when 0
      Graphics.update until all_data_loaded?
      action_play_game
      
    when 1
      @title_controls.pokedex_activated ? action_pokedex : action_show_credits
      
    when 2
      # Without the Pokédex button, the third button is Quit
      @title_controls.pokedex_activated ? action_show_credits : quit_game

    when 3
      quit_game
    end
  end
  
  def action_up
    return play_buzzer_se if @title_controls.index.zero?
    
    play_cursor_se
    @title_controls.index -= 1
  end
  
  def action_down
    max_index = @title_controls.pokedex_activated ? 3 : 2
    return play_buzzer_se if @title_controls.index == max_index
    
    play_cursor_se
    @title_controls.index += 1
  end
  
  def action_pokedex
    game_state = PokedexGlobal.fetch_any_game_state
    return unless game_state
    
    # L'écran titre montre la collection cumulée, pas la progression de la
    # sauvegarde dont on emprunte l'état.
    game_state.pokedex = PFM.dex_class.new(game_state)
    game_state.expand_global_var
    # Uniquement des parties à Pokédex local : la collection cumulée reste celle qu'on veut voir.
    PokedexGlobal.load_pokedex_info(force: true) if PokedexGlobal.local_pokedex?

    GamePlay.open_dex
  end
  
  private
  
  # exit (SystemExit) gets caught by PSDK's global rescue Exception handler
  # (Z_main.rb) and misreported as a crash with the "game crashed" screen.
  # exit! bypasses that entirely; the window is disposed explicitly first
  # to avoid leaving it in a bad state.
  # On Android, exit! doesn't end the game process: the app only closes the
  # game once Game.rb returns, so the main loop is ended the regular way.
  def quit_game
    play_decision_se
    if PSDK_PLATFORM == :android
      $scene = nil
      @running = false
      return
    end

    Graphics.window&.dispose
    exit!
  end
end