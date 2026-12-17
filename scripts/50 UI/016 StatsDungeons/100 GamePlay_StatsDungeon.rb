module GamePlay
  # Scene displaying end-of-dungeon statistics.
  #
  # Opened via GamePlay.open_stats_dungeon (script call in event).
  # Handles exp gain and dungeon counter increment on scene start.
  #
  # Input behaviour:
  #   :A  => fast-forward animation (show all stats instantly), only while animating
  #   :X  => close the scene at any time
  class StatsDungeon < BaseCleanUpdate::FrameBalanced

    def initialize
      super()
      @running = true
    end

    # Update graphics each frame (delegates to the UI panel)
    def update_graphics
      return unless @base_ui && @panel
      @base_ui.update_background_animation
      @panel.update
    end

    private

    # --- Scene lifecycle ---

    def create_graphics
      create_viewport
      create_base_ui
      create_panel
      Graphics.sort_z
    end

    def create_base_ui
      @base_ui = UI::StatsDungeonBase.new(@viewport)
    end

    def create_panel
      @panel = UI::StatsDungeon.new(@viewport)
    end

    # Overrides main_begin to trigger side-effects before the fade-in.
    # explo_increment_dungeon and give_exp_to_party are called here because
    # main_begin is the earliest point after create_graphics where the scene
    # is fully ready but not yet visible to the player.
    def main_begin
      explo_increment_dungeon
      super
      give_exp_to_party
    end

    # --- Input ---

    def update_inputs
      # Fast-forward animation with :A
      if @panel.fast_anim?
        @panel.show_all
        return false
      end

      # Close with :X (at any time)
      if @panel.done?
        @running = false
        return false
      end

      return true
    end

    # --- Side-effects ---

    # Increment the dungeon completion counter and update the honour level
    # every 5 completions (up to 15).
    def explo_increment_dungeon
      $game_variables[127] += 1
      finished = $game_variables[127]
      $game_variables[Yuki::Var::Honor_Level] += 1 if finished % 5 == 0 && finished.between?(5, 15)
    end

    # Distribute experience to the whole party at scene open.
    # Amount: 200 × multiplier stored in $game_variables[988] (defaults to 1 when 0).
    # give_exp_all is defined in Interpreter and requires a map interpreter context;
    # we borrow it from the current map's interpreter.
    # Distribute experience to the whole party at scene open.
    # Amount: 200 x multiplier stored in $game_variables[988] (defaults to 1 when 0).
    def give_exp_to_party
      multiplier = $game_variables[988].zero? ? 1 : $game_variables[988]
      exp = 200 * multiplier
      $actors.size.times { |i| give_exp_to_pokemon(i, exp) }
    end

    # Give exp to a single Pokemon, handling level-ups, skill learning and evolution.
    # Mirrors Interpreter#give_exp but uses display_message_and_wait instead of message().
    # @param index [Integer] party index
    # @param amount [Integer] exp amount
    def give_exp_to_pokemon(index, amount)
      index = index.clamp(0, $actors.size - 1)
      pokemon = $actors[index]
      return if pokemon.level >= $pokemon_party.level_max_limit || pokemon.egg?

      remaining = amount
      exp_to_next_lvl = pokemon.exp_lvl - pokemon.exp

      while remaining >= exp_to_next_lvl
        break if pokemon.level >= $pokemon_party.level_max_limit

        pokemon.exp += exp_to_next_lvl
        remaining -= exp_to_next_lvl
        exp_to_next_lvl = pokemon.exp_lvl - pokemon.exp
        next unless pokemon.exp >= pokemon.exp_lvl

        pokemon.level_up_stat_refresh
        pokemon.update_loyalty
        $game_system.me_play(Configs.sounds.level_up_me)
        PFM::Text.set_num3(pokemon.level.to_s, 1)
        display_message_and_wait(parse_text(18, 62, '[VAR 010C(0000)]' => pokemon.given_name))
        PFM::Text.reset_variables
        pokemon.check_skill_and_learn
        id, form = pokemon.evolve_check
        GamePlay.make_pokemon_evolve(pokemon, id, form, false) if id
      end

      pokemon.exp += remaining unless pokemon.level >= $pokemon_party.level_max_limit
    end
  end
end

# ---------------------------------------------------------------------------
# Base UI (GenericBase wrapper — no control buttons needed for this scene)
# ---------------------------------------------------------------------------
module UI
  class StatsDungeonBase < GenericBase
    private

    # @return [String] background image filename
    def background_filename
      return 'stats_dungeon/background'
    end

    # No animated background scroll needed
    def create_background_animation
      # intentionally left blank
    end

    # Return the name of the button background
    # @return [String]
    def button_background_filename
    end
  end
end

# ---------------------------------------------------------------------------
# Entry point — mirrors GamePlay.open_ev_manager pattern
# ---------------------------------------------------------------------------
module GamePlay
  class << self
    # Open the Stats Dungeon scene (call from a script event command)
    def open_stats_dungeon
      return current_scene.call_scene(StatsDungeon)
    end
  end
end

# ---------------------------------------------------------------------------
# Interpreter helper — kept for backwards-compatible script calls if needed
# ---------------------------------------------------------------------------
class Interpreter
  # Open the Stats Dungeon scene and block the interpreter until it closes.
  # Usage in event script: show_stats_dungeon
  def show_stats_dungeon
    GamePlay.open_stats_dungeon
    # This should not be here but it's the best place to put it to prevent a visual bug
    # where nearby events transform on the planted berries
    # keyword to find it easier : berries dungeon stats water grow
		(6..14).each do |id|
			Yuki::Berries.grow(id, 100)
			Yuki::Berries.water(id, 100) if $game_switches[148]
		end
  end
end