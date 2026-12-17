class Scene_Map < GamePlay::Base
    def display_dungeon_end
        display_message(ext_text(24,10)) # Stop !
    end
end