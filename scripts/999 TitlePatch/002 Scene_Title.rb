class Scene_Title < GamePlay::BaseCleanUpdate
  # Update the mouse
  # @param moved [Boolean]
  def update_mouse(moved)
    return unless @title_controls
    
    if moved
      if @title_controls.play_bg.mouse_in? && @title_controls.index != 0
        play_cursor_se
        @title_controls.index = 0
        
      elsif @title_controls.pokedex_activated &&
        @title_controls.pokedex_bg.mouse_in? &&
        @title_controls.index != 1
        play_cursor_se
        @title_controls.index = 1
        
      elsif @title_controls.credit_bg.mouse_in? &&
        @title_controls.index != (@title_controls.pokedex_activated ? 2 : 1)
        play_cursor_se
        @title_controls.index = (@title_controls.pokedex_activated ? 2 : 1)
        
      elsif @title_controls.quit_bg.mouse_in? &&
        @title_controls.index != (@title_controls.pokedex_activated ? 3 : 2)
        play_cursor_se
        @title_controls.index = (@title_controls.pokedex_activated ? 3 : 2)
      end
      
    elsif Mouse.trigger?(:LEFT)
      if @title_controls.play_bg.mouse_in? ||
        (@title_controls.pokedex_activated && @title_controls.pokedex_bg.mouse_in?) ||
        @title_controls.credit_bg.mouse_in? ||
        @title_controls.quit_bg.mouse_in?
        action_a
      end
    end
  end
end
