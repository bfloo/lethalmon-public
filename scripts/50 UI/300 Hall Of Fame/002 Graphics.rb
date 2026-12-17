module GamePlay
  class Hall_of_Fame

    include UI::Hall_of_Fame

    # Create the graphics for the UI
    def create_graphics
      super()
      create_background
      create_type_background
      create_pokemon_battler_stack
      create_pokemon_text_boxes
      create_congratulation_text_boxes
      create_pokemon_stars_animation
      create_graveyard_anim
      create_turning_ball
      create_party_battler_stack
      create_league_champion_text_box
      create_trainer_infos_text_box
      create_end_stars
      create_fade_sprite
    end
  
    # Create the fade sprite for the end transition
    def create_fade_sprite
      @fade_sprite = Sprite.new(@viewport)
      @fade_sprite.set_bitmap('hall_of_fame/black_background', :interface)
      @fade_sprite.opacity = 0
      @fade_sprite.z = 9999
    end
  end
end