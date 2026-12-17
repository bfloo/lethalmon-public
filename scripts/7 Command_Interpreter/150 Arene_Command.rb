class Interpreter

  def toggle_elec(id, map)
    blocker = {
      7 => [7, 16, 17],
      8 => [8, 18, 19],
      9 =>[9, 20, 21],
      10 => [10, 22, 23],
      11 => [11, 28, 29],
      12 => [12, 24, 25, 26, 27]
    }

    current_state = get_self_switch('A', blocker[id].first, map)

    new_state = !current_state

    blocker[id].each do |event_id|
      set_self_switch(new_state, 'A', event_id, map)
    end
  end

  # Permet de replacer les nénuphars correctement en cas de sauvegarde dans l'arène
  def water_gym_nenuphar
    #  Nénuphar A
    case $game_variables[950]
    when 0
      get_character(3).moveto(10, 42)
    when 1
      get_character(3).moveto(13, 42)
    else # 2
      get_character(3).moveto(13, 33)
    end

    # Nénuphar B
    case $game_variables[949]
    when 0
      get_character(1).moveto(16, 42)
    else # 1
      get_character(1).moveto(22, 42)
    end

    #  Nénuphar C
    case $game_variables[948]
    when 0
      get_character(4).moveto(10, 30)
    when 1
      get_character(4).moveto(7, 30)
    else # 2
      get_character(4).moveto(7, 27)
    end

    # Nénuphar D
    case $game_variables[947]
    when 0
      get_character(5).moveto(13, 21)
    else # 1
      get_character(5).moveto(13, 27)
    end

    # Nénuphar E
    case $game_variables[946]
    when 0
      get_character(6).moveto(16, 21)
    else # 1
      get_character(6).moveto(22, 21)
    end

    #  Nénuphar F
    case $game_variables[945]
    when 0
      get_character(7).moveto(19, 15)
    when 1
      get_character(7).moveto(16, 15)
    else # 2
      get_character(7).moveto(16, 45)
    end
  end

  # Repositionnement des araignées après une sauvegarde
  def bug_gym_spiders
    # Araignée de gauche
    $game_switches[926] ? get_character(5).moveto(21, 37) : get_character(5).moveto(15, 44)

    # Araignée du milieu
    $game_switches[927] ? get_character(3).moveto(27, 37) : get_character(3).moveto(21, 44)

    # Araignée de droite
    $game_switches[928] ? get_character(7).moveto(15, 37) : get_character(7).moveto(27, 44)

    # Araignée B (second puzzle)
    case $game_variables[935]
    when 0
      get_character(10).moveto(21, 29)
    when 1
      get_character(10).moveto(15, 22)
    when 2
      get_character(10).moveto(27, 22)
    when 3
      get_character(10).moveto(15, 29)
    else # 4
      get_character(10).moveto(21, 22)
    end
  end

  def bug_gym_toggle_switch(color)
    case color
    when "red"
      current_state = $game_switches[924]
      $game_switches[924] = !current_state
    when "blue"
      current_state = $game_switches[925]
      $game_switches[925] = !current_state
    else
      log_error("Mauvaise couleur")
    end
  end

  def psy_gym_question
    questions = [
      nil,  # index 0 ignoré
      [0, 1, 2, 1],
      [3, 4, 5, 0],
      [6, 7, 8, 0],
      [9, 10, 11, 1],
      [12, 13, 14, 0],
      [15, 16, 17, 1],
      [18, 19, 20, 0],
      [21, 22, 23, 0],
      [24, 25, 26, 1],
      [27, 28, 29, 0],
      [30, 31, 32, 1]
    ]

    if $game_variables[934] == 0
      id_question = rand(1...questions.size)
      $game_variables[934] = id_question
    else
      previous_id = $game_variables[934]
      # Éviter de tirer la même question
      loop do
        id_question = rand(1...questions.size)
        break if id_question != previous_id
      end
    end

    q = questions[id_question]
    answer = message(ext_text(58, q[0]), 0, ext_text(58, q[1]), ext_text(58, q[2]))
    $game_switches[923] = (answer == q[3])
  end

  def poison_gym_bridge
    $game_variables[933] += 1
    Audio.se_play('audio/se/Switch')
    if $game_variables[933] == 1
      delete_event_forever(3)
      delete_event_forever(4)
      set_self_switch(true, "A", 5, 73)
      set_self_switch(true, "A", 1, 73)
      $scene.message_window.auto_skip = true
      message(ext_text(59, 0))
    else
      delete_event_forever(2)
      delete_event_forever(6)
      delete_event_forever(7)
      set_self_switch(true, "B", 1, 73)
      $scene.message_window.auto_skip = true
      message(ext_text(59, 1))
    end
  end

  # Reset Elite 4's event self set switch in case of a lose
  def reset_elite_ss
    $game_switches[Yuki::Sw::Lost_E4] = true

     # Eir
    set_self_switch(false, "A", 1, 93)
     # Eir's Door and the event blocking the way
    (2..4).each do |id|
      set_self_switch(false, "A", id, 93)
    end

     # Silas
    set_self_switch(false, "A", 1, 94)
     # Silas's Door and the event blocking the way
    (2..4).each do |id|
      set_self_switch(false, "A", id, 94) # Silas's door
    end

    # Pendral
    set_self_switch(false, "A", 1, 95)
    # Pendral's door and event block the way
    (2..4).each do |id|
      set_self_switch(false, "A", id, 95)
    end

    # Judith
    set_self_switch(false, "A", 1, 96)
     # Judith's door and event blocking the way
     (2..4).each do |id|
      set_self_switch(false, "A", id, 96)
     end

    # Vaelis
    set_self_switch(false, "A", 1, 97)
     # Vaelis's door and event blocking the way
     (2..4).each do |id|
      set_self_switch(false, "A", id, 97)
     end
  end


  def ghost_gym_puzzle
    first_room = rand(1..2)
    case first_room
    when 1
      delete_event_forever_map_id(2, 115)
    when 2
      delete_event_forever_map_id(1, 115)
    end

    $user_data[:first_room_switch] = [true, false].sample

    set_self_switch($user_data[:first_room_switch], "A", first_room, 115)

    second_room = rand(3..6)
    case second_room
    when 3
      delete_event_forever_map_id(4, 115)
      delete_event_forever_map_id(5, 115)
      delete_event_forever_map_id(6, 115)
    when 4
      delete_event_forever_map_id(3, 115)
      delete_event_forever_map_id(5, 115)
      delete_event_forever_map_id(6, 115)
    when 5
      delete_event_forever_map_id(3, 115)
      delete_event_forever_map_id(4, 115)
      delete_event_forever_map_id(6, 115)
    when 6
      delete_event_forever_map_id(3, 115)
      delete_event_forever_map_id(4, 115)
      delete_event_forever_map_id(5, 115)
    end

    $user_data[:second_room_switch] = [true, false].sample

    set_self_switch($user_data[:second_room_switch], "A", second_room, 115)
  end

  def good_door_1?
    case $game_variables[916]
    when 1
      if $user_data[:first_room_switch] == true
        return false
      else
        return true
      end
    when 2
      if $user_data[:first_room_switch] == true
        return true
      else
        return false
      end
    end
  end

  def good_door_2?
    case $game_variables[916]
    when 1
      if $user_data[:second_room_switch] == true
        return false
      else
        return true
      end
    when 2
      if $user_data[:second_room_switch] == true
        return true
      else
        return false
      end
    end
  end

  def ghost_gym_dl_part1
    NuriYuri::DynamicLight.start do |dl|
      # Obscurité de la salle
      dl.add(19, 16, 21)

      # Torche du joueur
      dl.add(0, 1, 19)
      p_light = dl.add(0, 6, 1, 0, 0, 0.2, type: dl::ScalableDLS)
      dl.light_sprite(p_light).y_offset = -4

      (21..50).each do |event_id|
        # Halo large autour de la statue, éclaire la zone au moment du peak (rayon ~60px)
        id_wide = dl.add(event_id, 7, 20, 0, 0, 0.3, type: dl::ScalableDLS)
        dl.light_sprite(id_wide).y_offset = -4

        # Yeux de la statue (halo serré, suit l'anim RMXP des yeux)
        id_eyes = dl.add(event_id, 17, 20, 0, 0, 0.133, type: dl::ScalableDLS)
        dl.light_sprite(id_eyes).y_offset = -4
      end
    end
  end

  def ghost_gym_dl_part2
    NuriYuri::DynamicLight.start do |dl|
      # Obscurité de la salle
      dl.add(19, 16, 21)

      # Torche du joueur
      dl.add(0, 1, 19)
      p_light = dl.add(0, 6, 1, 0, 0, 0.2, type: dl::ScalableDLS)
      dl.light_sprite(p_light).y_offset = -4

      (51..230).each do |event_id|
        # Halo large autour de la statue, éclaire la zone au moment du peak (rayon ~60px)
        id_wide = dl.add(event_id, 7, 20, 0, 0, 0.3, type: dl::ScalableDLS)
        dl.light_sprite(id_wide).y_offset = -4

        # Yeux de la statue (halo serré, suit l'anim RMXP des yeux)
        id_eyes = dl.add(event_id, 17, 20, 0, 0, 0.133, type: dl::ScalableDLS)
        dl.light_sprite(id_eyes).y_offset = -4
      end
    end
  end

  def first_trainer_ss_dragon
    [2, 5, 8].each { |id| set_self_switch(true, "A", id, 128) rescue nil }
  end

  def second_trainer_ss_dragon
    [3, 6, 9].each { |id| set_self_switch(true, "A", id, 128) rescue nil }
  end

  def gymleader_trainer_ss_dragon
    [4, 7, 10].each { |id| set_self_switch(true, "A", id, 128) rescue nil }
  end

end