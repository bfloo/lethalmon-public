module GamePlay
  # Scene responsive of showing credits
  class CreditScene < BaseCleanUpdate
    # Create the credits scene (body of the PSDK one)
    def initialize
      # Fin de l'histoire seulement si les crédits partent de la map : ceux de l'écran titre ne sauvegardent rien.
      # Le bouton Pokédex du titre a pu y charger les globales d'une save ($game_switches, $game_map sans @map).
      @story_end = $scene.is_a?(Scene_Map)
      super(true)
      @config = Configs.credits_config
    end

    # Process called when the scene ends
    def main_end
      super
      unless @story_end && $game_switches
        $scene = Scheduler.get_boot_scene
        return
      end
      discovery_mode   = $game_switches[Yuki::Sw::DISCOVERY_MODE]
      bad_ending = $game_switches[Yuki::Sw::BAD_ENDING]

      if discovery_mode
        $game_switches[Yuki::Sw::GOT_CREDIT] = true
        if bad_ending
          $game_switches[Yuki::Sw::RETRY_E4] = false
          $game_switches[Yuki::Sw::BAD_END_DISCOVERY] = true
          GamePlay::Save.save
          $scene = Scheduler.get_boot_scene
        else
          $game_switches[Yuki::Sw::RETRY_E4] = false
          $game_switches[Yuki::Sw::GOOD_END_DISCOVERY] = true
          GamePlay::Save.save
          $scene = Scheduler.get_boot_scene
        end
      else
        if bad_ending
          $game_switches[Yuki::Sw::GOT_CREDIT] = true
          $game_switches[Yuki::Sw::RETRY_E4] = false
          $game_switches[Yuki::Sw::BAD_END_CLASSIC] = true
          GamePlay::Save.save
          $scene = Scheduler.get_boot_scene
        else
          $game_switches[Yuki::Sw::GOT_CREDIT] = true
          $game_switches[Yuki::Sw::RETRY_E4] = false
          $game_switches[Yuki::Sw::GOOD_END_CLASSIC] = true
          GamePlay::Save.save
          $scene = Scheduler.get_boot_scene
        end
      end
    end
  end
end
