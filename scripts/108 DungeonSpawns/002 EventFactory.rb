module DungeonSpawns
  # Construction des RPG::Event des spawns (tous les champs doivent être renseignés)
  module EventFactory
    module_function

    # @param id [Integer]
    # @param x [Integer]
    # @param y [Integer]
    # @param pokemon [PFM::Pokemon] shiny déjà fixé (character_name est mis en cache)
    # @param zone [Hash]
    # @param wander_speed [Integer]
    # @return [RPG::Event]
    def pokemon(id, x, y, pokemon, zone, wander_speed)
      page = page(pokemon.character_name, trigger: 2, step_anime: true, direction_fix: false,
                                          move_speed: wander_speed, scripts: [POKEMON_SCRIPT])
      return event(id, x, y, name(surf: zone[:surf], shadow: zone[:shadow]), page)
    end

    # Spiritomb de la rencontre des orbes (hors zone, immobile)
    # @param pokemon [PFM::Pokemon]
    # @return [RPG::Event]
    def spiritomb(id, x, y, pokemon)
      page = page(pokemon.character_name, trigger: 2, step_anime: true, direction_fix: false,
                                          move_speed: 2, scripts: SPIRITOMB_SCRIPTS)
      return event(id, x, y, name(surf: false, shadow: true), page)
    end

    # Orbe de Spiritomb : animée, flottante (sans ombre)
    # @param charset [String]
    # @return [RPG::Event]
    def orb(id, x, y, charset)
      page = page(charset, trigger: 0, step_anime: true, direction_fix: true, move_speed: 3, scripts: [ORB_SCRIPT])
      return event(id, x, y, name(surf: false, shadow: false), page)
    end

    # @param id [Integer]
    # @param x [Integer]
    # @param y [Integer]
    # @param charset [String]
    # @return [RPG::Event]
    def ball(id, x, y, charset)
      page = page(charset, trigger: 0, step_anime: false, direction_fix: true, move_speed: 3, scripts: BALL_SCRIPTS)
      return event(id, x, y, name(surf: false, shadow: true), page)
    end

    # Nom de l'event (« § » en 1er caractère : sans ombre, « surf_ » : reste dans l'eau)
    # @param surf [Boolean]
    # @param shadow [Boolean]
    # @return [String]
    def name(surf:, shadow:)
      return "#{Sprite_Character::SHADOW_TAG unless shadow}#{Game_Event::SURFING_TAG if surf}#{EVENT_NAME}"
    end

    # @return [RPG::Event]
    def event(id, x, y, name, page)
      event = RPG::Event.new
      event.id = id
      event.name = name
      event.x = x
      event.y = y
      event.pages = [page]
      return event
    end

    # Page unique, sans condition, invisible à la création
    # @return [RPG::Event::Page]
    def page(character_name, trigger:, step_anime:, direction_fix:, move_speed:, scripts:)
      page = RPG::Event::Page.new
      page.condition = RPG::Event::Page::Condition.new
      page.graphic = graphic(character_name)
      page.move_type = 0
      page.move_speed = move_speed
      page.move_frequency = 3
      page.move_route = RPG::MoveRoute.new
      page.walk_anime = true
      page.step_anime = step_anime
      page.direction_fix = direction_fix
      page.through = false
      page.always_on_top = false
      page.trigger = trigger
      page.list = scripts.map { |script| command(355, [script]) } << command(0, [])
      return page
    end

    # @return [RPG::Event::Page::Graphic]
    def graphic(character_name)
      graphic = RPG::Event::Page::Graphic.new
      graphic.tile_id = 0
      graphic.character_name = character_name
      graphic.character_hue = 0
      graphic.direction = 2
      graphic.pattern = 0
      graphic.opacity = 0
      graphic.blend_type = 0
      return graphic
    end

    # @return [RPG::EventCommand]
    def command(code, parameters)
      command = RPG::EventCommand.new
      command.code = code
      command.indent = 0
      command.parameters = parameters
      return command
    end
  end
end
