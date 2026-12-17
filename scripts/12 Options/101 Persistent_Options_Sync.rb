# Generalizes the persistence mechanism already used for --scale/--lang (see
# "50 UI/006 Options/012 Options_Scene.rb") to every other game option, so a
# value changed on one save is shared by every save/new game instead of being
# reset to the hardcoded PFM::Options defaults each time.
#
# .gameopts already stores --scale/--lang and is re-read on every boot before
# any save exists, so it's reused here as the single source of truth for all
# other options too, instead of introducing a second config file.
#
# Deliberately NOT using PARGV.define_arg/PARGV[] here: PARGV[] reads a value
# cached in memory by PARGV.parse, which only runs once very early at boot.
# A soft reset (return to title, or Scene_Title -> Continue) never re-runs
# that boot sequence, so PARGV[] would keep serving the pre-change value for
# the rest of the process even though .gameopts was already updated on disk
# (only closing and reopening the game would pick it up). PARGV.game_opt(name)
# re-reads .gameopts straight from disk on every call, so it's used instead
# and always reflects the latest value, soft reset or not.

module GamePlay
  class Options
    # PREDEFINED_OPTIONS keys (other than :screen_scale/:language, which
    # already have their own dedicated persistence logic below) that should
    # be written to .gameopts and shared across every save.
    GLOBAL_OPTION_KEYS = %i[
      volume message_speed message_frame battle_animation battle_style auto_run
      catch_rename auto_save keyboard_binding toggled_running_choice toggled_manually_pc
      hp_bar_palette stat_marker_palette
    ].freeze

    # $options attributes above whose value must be read/written as a
    # true/false string in .gameopts rather than as-is.
    BOOLEAN_GLOBAL_ATTRIBUTES = %i[
      show_animation battle_mode auto_run catch_rename auto_save keyboard_binding
      toggled_running_choice toggled_manually_pc
    ].freeze

    # $options attributes above whose value must be read back as an Integer.
    INTEGER_GLOBAL_ATTRIBUTES = %i[master_volume message_speed].freeze

    # Update the game options that should persist in .gameopts
    def update_persistent_game_options
      opts = []
      opts << "--scale=#{$options.screen_scale}" if @modified_options.include?(:screen_scale)
      opts << "--lang=#{$options.language}" if @modified_options.include?(:language)
      (@modified_options & GLOBAL_OPTION_KEYS).each do |sym|
        option = @options[sym]
        next unless option

        opts << "--#{option.getter}=#{$options.send(option.getter)}"
      end
      return nil if opts.empty?

      return PARGV.update_game_opts(*opts)
    end
  end
end

module PFM
  class GameState
    # Runs after the core :options hook ($options = @options already
    # assigned). Covers new game, save load and save-slot switching alike,
    # since all three always go through #expand_global_var.
    on_expand_global_variables(:persistent_options_sync) do
      # Defensive defaults for project-added options: an old save created
      # before a given option plugin was installed has no ivar for it at all
      # (Marshal simply never set it), same pattern as :nuzlocke above.
      @options.auto_save = false if @options.auto_save.nil?
      @options.keyboard_binding = true if @options.keyboard_binding.nil?
      @options.toggled_running_choice = true if @options.toggled_running_choice.nil?
      @options.toggled_manually_pc = true if @options.toggled_manually_pc.nil?
      @options.hp_bar_palette ||= 'classic'
      @options.stat_marker_palette ||= 'classic'

      # screen_scale has no PARGV key of its own here: resync it against the
      # actual window resolution (the only real source of truth) instead of
      # trusting whatever was historically stored inside this particular
      # save. This is what fixes saves showing a stale resolution value.
      real_scale = Graphics.window.settings[3]
      @options.screen_scale = real_scale if @options.screen_scale != real_scale

      GamePlay::Options::GLOBAL_OPTION_KEYS.each do |sym|
        attribute = GamePlay::Options::PREDEFINED_OPTIONS[sym]&.last
        next unless attribute

        raw_value = PARGV.game_opt(attribute)
        next if raw_value.nil?

        value = if GamePlay::Options::BOOLEAN_GLOBAL_ATTRIBUTES.include?(attribute)
                  raw_value == 'true'
                elsif GamePlay::Options::INTEGER_GLOBAL_ATTRIBUTES.include?(attribute)
                  raw_value.to_i
                else
                  raw_value
                end
        next if @options.send(attribute) == value

        @options.send(:"#{attribute}=", value)
      end
    end
  end
end
