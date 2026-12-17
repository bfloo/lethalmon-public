module PFM
  class Trainer
    # Set the got state of a badge
    # @param badge_num [1, 2, 3, 4, 5, 6, 7, 8] the badge
    # @param region [Integer] the region id (starting by 1)
    # @param value [Boolean] the got state of the badge
    def set_badge(badge_num, region = 1, value = true, sprite_index = nil)
      region -= 1
      badge_num -= 1
      if (region * 8) >= @badges.size || badge_num < 0 || badge_num > 7
        log_error('Numéro de badge ou région invalide. PSDK_ERR n°000_007')
      else
        @badges[(region * 8) + badge_num] = value
        if value && sprite_index
          @badge_sprites[[region + 1, badge_num + 1]] = sprite_index
        end
      end
    end

    # Create a new Trainer
    # @param game_state [PFM::GameState] variable responsive of containing the whole game state for easier access
    def initialize(game_state = PFM.game_state)
      @name_boy = default_male_name
      @name_girl = default_female_name
      @game_state = game_state
      game_state.game_switches[Yuki::Sw::Gender] = @playing_girl = false
      game_state.game_variables[Yuki::Var::Player_ID] = @id_boy = rand(0x3FFFFFFF)
      @id_girl = (@id_boy ^ 0x28F4AB4C)
      @start_time = Time.new.to_i
      @play_time = 0
      @badges = Array.new(6 * 8, false)
      @region = 0
      @game_version = Configs.infos.game_version
      @current_version = PSDK_VERSION
      @time_counter = 0
      load_time
      @badge_sprites = {}
    end

    attr_accessor :badge_sprites
  end
end