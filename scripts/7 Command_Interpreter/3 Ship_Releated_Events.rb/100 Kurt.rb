class Interpreter

  NOIGRUME_TO_BALL = {
    :white_apricorn => :fast_ball,
    :blue_apricorn  => :lure_ball,
    :yellow_apricorn => :moon_ball,
    :black_apricorn  => :heavy_ball,
    :red_apricorn    => :level_ball,
    :pink_apricorn   => :love_ball,
    :green_apricorn  => :friend_ball
  }
  def donner_fargas_ball
    new_ball = NOIGRUME_TO_BALL[@stored_item]

    if new_ball
      $bag.remove_item(@stored_item, 1)
      $user_data[:apricorn_not_given].delete(@stored_item)
      $user_data[:ball_given] << new_ball

      # Validation objectif
      objective_id = APRICORN_OBJECTIVES[new_ball]
      if objective_id
        $quests.complete_custom_objective(4, objective_id)
        $quests.check_up_signal
      end

      $game_switches[944] = true
    else
      $game_switches[944] = false
    end
  end

  APRICORN_OBJECTIVES = {
    :lure_ball   => 0, # Bleu
    :level_ball  => 1, # Rouge
    :moon_ball   => 2, # Jaune
    :heavy_ball  => 3, # Noir
    :fast_ball   => 4, # Blanc
    :friend_ball => 5, # Vert
    :love_ball   => 6  # Rose
  }

  # Mapping entre les noigrumes et leurs switches
  APRICORN_SWITCHES = {
    :level_ball   => 451, # Red
    :lure_ball  => 452, # Blue
    :moon_ball => 453, # Yellow
    :friend_ball  => 454, # Green
    :love_ball   => 455, # Pink
    :fast_ball  => 456, # White
    :heavy_ball  => 457 # Black
  }

  # Fonction pour activer les switches selon les noigrumes donnés
  def activate_apricorn_switches
    return unless $user_data[:ball_given]

    $game_switches[458] = true
    $user_data[:ball_given].each do |apricorn|
      switch_id = APRICORN_SWITCHES[apricorn]
      $game_switches[switch_id] = true if switch_id
    end
  end
end