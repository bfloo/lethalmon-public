# Confirmed via the debug console (a boss taking a hit that both breaks a bar and triggers an SOS
# call, then immediately counter-attacking): while the raw RMXP move animation plays, nothing else
# on screen animates — not even the Pokémon's own idle sprite bob. Whatever custom tween (a info
# bar's go_in/go_out slide, PFM::Pokemon::001 Initialize) was still mid-flight the instant that
# animation starts just freezes in place until it ends, then jumps straight to wherever it should
# have been by then. That's why a boss's own bar/the newly arrived ally's bar can look stuck for
# the ~2s its counter-attack's animation plays, even though Battle::Move#play_animation already
# calls visual.wait_for_animation right before this — the flashy effect below is only reachable if
# that wait already returned, so it isn't a race with anything visual.wait_for_animation itself
# tracks; it's that this loop below never gives the rest of the scene a chance to progress at all.
#
# Root cause: PSP.animation (pokemonsdk/scripts/5 Battle/99 Pokemon Script Project/
# 00200 Scene_Battle___PSP_add.rb) drives the animation sprite with its own tight loop —
# `while sp.effect?; sp.update; ...; Graphics.update; end` — that only ever updates that one
# throwaway sprite and flips the screen. It never calls Battle::Visual#update (the method that
# ticks info bar go_in/go_out tweens, ability/item bars, the weather sprite, every battler's own
# idle animation...), so none of that progresses for the whole duration of the flashy effect.
# Fix: tick Battle::Visual#update alongside it, exactly like every other wait loop in this engine
# already does (Battle::Visual#wait_for_animation, #wait_for_sprites, #scene_update_proc all call
# back into the scene/visual each frame) — this is the one RMXP-era loop that doesn't.
module PSP
  module_function

  # Perform an animation on a sprite
  # @param src_sprite [RPG::Sprite] source sprite
  # @param id [Integer] ID of the animation
  # @param reverse [Boolean] is the animation reversed
  def animation(src_sprite, id, reverse = false)
    in_battle_scene = $scene.is_a?(Battle::Scene)
    in_battle_3d = in_battle_scene && $scene.visual.is_a?(Battle::Visual3D)
    (sp = @main_sprite).x = src_sprite.x
    sp.x += Graphics.width / 2 if in_battle_3d
    sp.y = src_sprite.y
    sp.y += Graphics.height / 2 if in_battle_3d
    sp.z = src_sprite.z
    sp.ox = src_sprite.ox
    sp.oy = src_sprite.oy
    sp.bitmap = src_sprite.bitmap
    sp.zoom_x = sp.zoom_y = src_sprite.zoom_x
    sp.shader = src_sprite.shader unless in_battle_3d
    visible = src_sprite.visible
    sp.opacity = src_sprite.opacity
    src_sprite.visible = false
    animation = $data_animations[id]
    if animation
      sp.register_position
      sp.animation(animation, true, reverse)
      while sp.effect?
        sp.update
        sp.viewport.need_to_sort = true
        sp.viewport.sort_z
        $scene.visual.update if in_battle_scene
        Graphics.update
        Graphics.update while Graphics::FPSBalancer.global.skipping?
      end
      sp.reset_position
      sp.update
      Graphics.update
    end
    sp&.viewport&.color&.set(0, 0, 0, 0) # Fix flash
    src_sprite.visible = visible
    sp.bitmap = nil
    sp.shader = nil
  end
end
