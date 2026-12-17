class Interpreter 
  # Sequence to call before start trainer battle
  # @param phrase [String] the full speech of the trainer
  # @param eye_bgm [String, Array, Integer] String => filepath, Array => filepath + volume + pitch, Integer => music from trainer resources
  # @param exclamation_se [String, Array] SE to play when the trainer detect the player
  # @example Simple eye sequence
  #   trainer_eye_sequence('Hello!')
  # @example Eye sequence with another eye_bgm
  #   trainer_eye_sequence('Hello!', eye_bgm: 'audio/bgm/pkmrs-enc7')
  def trainer_sequence_nomove_noexcla(phrase, eye_bgm: Configs.sounds.default_eye_bgm, exclamation_se: Configs.sounds.default_exclamation_se)
    character = get_character(@event_id)
    character.turn_toward_player
    front_coordinates = $game_player.front_tile
    eye_bgm = determine_eye_sequence_bgm(eye_bgm)
    $game_system.temporary_bgm_play(eye_bgm, position: 0)
    character.turn_toward_player
    $game_player.turn_toward_character(character)
    # We do the speech
    text = PFM::Text.parse_string_for_messages(phrase)
    message(text)
    @wait_count = 2
  end
  alias trainer_moveless_exclaless trainer_sequence_nomove_noexcla
  
  
  # Sequence to call before start trainer battle
  # @param phrase [String] the full speech of the trainer
  # @param eye_bgm [String, Array, Integer] String => filepath, Array => filepath + volume + pitch, Integer => music from trainer resources
  # @param exclamation_se [String, Array] SE to play when the trainer detect the player
  # @example Simple eye sequence
  #   trainer_eye_sequence('Hello!')
  # @example Eye sequence with another eye_bgm
  #   trainer_eye_sequence('Hello!', eye_bgm: 'audio/bgm/pkmrs-enc7')
  def trainer_sequence_nomove(phrase, eye_bgm: Configs.sounds.default_eye_bgm, exclamation_se: Configs.sounds.default_exclamation_se)
    character = get_character(@event_id)
    character.turn_toward_player
    front_coordinates = $game_player.front_tile
    # Unless the player triggered the event we show the exclamation
    unless character.x == front_coordinates.first && character.y == front_coordinates.last
      Audio.se_play(*exclamation_se)
      emotion(:exclamation)
      EXCLAMATION_PARTICLE_DURATION.times do
        move_player_and_update_graphics
      end
    end
    eye_bgm = determine_eye_sequence_bgm(eye_bgm)
    Audio.bgm_play(*eye_bgm) # Je sais pas si je garde ça
    character.turn_toward_player
    $game_player.turn_toward_character(character)
    # We do the speech
    text = PFM::Text.parse_string_for_messages(phrase)
    message(text)
    @wait_count = 2
  end

  # Sequence to call before start trainer battle
  # @param phrase [String] the full speech of the trainer
  # @param eye_bgm [String, Array, Integer] String => filepath, Array => filepath + volume + pitch, Integer => music from trainer resources
  # @param exclamation_se [String, Array] SE to play when the trainer detect the player
  # @example Simple eye sequence
  #   trainer_eye_sequence('Hello!')
  # @example Eye sequence with another eye_bgm
  #   trainer_eye_sequence('Hello!', eye_bgm: 'audio/bgm/pkmrs-enc7')
  def trainer_eye_sequence_nobgm(phrase, cry_pokemon, exclamation_se: Configs.sounds.default_exclamation_se)
    character = get_character(@event_id)
    character.turn_toward_player
    front_coordinates = $game_player.front_tile
    # Unless the player triggered the event we show the exclamation
    unless character.x == front_coordinates.first && character.y == front_coordinates.last
      Audio.se_play(*exclamation_se)
      emotion(:exclamation)
      EXCLAMATION_PARTICLE_DURATION.times do
        move_player_and_update_graphics
      end
    end
    # We move to the trainer
    while (($game_player.x - character.x).abs + ($game_player.y - character.y).abs) > 1
      character.move_toward_player
      move_player_and_update_graphics while character.moving?
    end
    character.turn_toward_player
    $game_player.turn_toward_character(character)
    # We do the speech
    cry_pokemon(cry_pokemon)
    text = PFM::Text.parse_string_for_messages(phrase)
    message(text)
    @wait_count = 2
  end

end
