# =============================================================================
# 220_TerrainVisualHook.rb
#
# Hooks the custom terrain visual system (UI::TerrainSprite) into Battle::Visual
# via prepend.
#
# Since PSDK 26.58, Battle::Logic::FTerrainChangeHandler#fterrain_change calls
# @scene.visual.show_terrain_animation(fterrain_type, last_fterrain) directly,
# so no extra effect is needed to catch terrain changes: overriding
# Visual#show_terrain_animation is enough, and it fully replaces the native
# UI::TerrainAnimation pipeline (which is neutralized in
# `scripts/0 Temporaire/130 Disable PSDK Terrain Animations.rb`).
# =============================================================================

# ---------------------------------------------------------------------------
# 1. Inject TerrainSprite lifecycle into Battle::Visual
# ---------------------------------------------------------------------------
module Battle
  class Visual
    module TerrainAnimationHook
      # Create the terrain sprite once the real graphics (and @viewport) exist.
      # @note Deliberately NOT done in #initialize: at that point @viewport is
      #   still nil (Visual#initialize does not create it, Visual#create_graphics
      #   does, called later by Scene#main_begin). Initializing the terrain
      #   sprite too early would make it capture a nil viewport forever, which
      #   crashes ("First parameter type of Sprite constructor is unknown") the
      #   first time a terrain animation actually needs to spawn sprites (e.g. a
      #   terrain-setting ability triggering on switch-in).
      def create_graphics
        super
        init_terrain_sprite
      end

      # Update the terrain sprite every frame
      def update
        super
        @terrain_sprite&.update
      end

      # Show (or stop) the terrain animation for the given terrain type.
      # Passing :none stops the current animation.
      # Deliberately does not call super: the native PSDK terrain animation is
      # replaced by UI::TerrainSprite.
      # @param terrain [Symbol] :none | :electric_terrain | :grassy_terrain | :misty_terrain | :psychic_terrain
      # @param last_terrain [Symbol] db_symbol of the previous terrain
      # @return [void]
      def show_terrain_animation(terrain, last_terrain = :none)
        return if terrain == last_terrain

        @terrain_sprite&.show_terrain_animation(terrain)
      end

      # Gracefully stop the terrain animation and free its sprites
      # @return [void]
      def stop_terrain_animation
        @terrain_sprite&.stop_current_animation
      end

      # Release the terrain sprites before the viewports are disposed
      # @return [void]
      def dispose
        stop_terrain_animation
        super
      end

      private

      # Create the TerrainSprite bound to the main battle viewport, the one
      # holding the background and the battlers.
      # @return [void]
      def init_terrain_sprite
        @terrain_sprite = UI::TerrainSprite.new(@viewport, @scene)
      end
    end

    prepend TerrainAnimationHook
  end
end

# ---------------------------------------------------------------------------
# 2. Note on terrain change detection
#
# Every terrain change goes through Battle::Logic::FTerrainChangeHandler#
# fterrain_change (moves, abilities, terrain expiration, Ice Spinner...), which
# calls @scene.visual.show_terrain_animation itself. The former
# Effects::TerrainVisualTrigger permanent effect (on_post_fterrain_change) is
# therefore no longer needed: keeping it would restart the animation a second
# time on every terrain change.
# ---------------------------------------------------------------------------