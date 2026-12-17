# Lance le Mining Game sans exiger le Kit Explorateur (:explorer_kit) dans le sac
class Interpreter
  def open_mining_game(param = nil, music_filename = GamePlay::MiningGame::DEFAULT_MUSIC, delete_after: true, grid_handler: nil)
    puts "OUI"
    message_id = $game_map.events[@event_id].event.name.downcase.include?('miningrock') ? 2 : 0
    return unless yes_no_choice(ext_text(9005, message_id))

    $scene.call_scene(GamePlay::MiningGame, param, music_filename, grid_handler: grid_handler, fade_out_params: [:mining_game, 0])
    @wait_count = 2
    delete_this_event_forever if delete_after
  end
  # L'alias du core pointe encore sur l'ancienne méthode : on le refait
  alias mining_game open_mining_game
end
