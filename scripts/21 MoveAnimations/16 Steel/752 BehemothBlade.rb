ya = Yuki::Animation
# Behemoth Blade (Gladius Maximus) — Zacian's signature: its fang lengthens into a colossal blade
# for a single decisive slash. Night Slash's quicker cross-flash plays first, as the blade
# "materializing" beat, then Sacred Sword's slash sheet (already the right silhouette and scale for
# a giant blade) finishes the swing — both re-tinted ice-blue/silver for Zacian instead of their
# usual dark purple / gold.
ZACIAN_TONE = [0.55, 0.85, 1, 1]

animation_user = ya.player(ya.wait(0.18), ya.user_lunge(0.4, 30, -15))

flash_frames = [[0, 0.06], [1, 0.06], [2, 0.06]]
flash_sprite_frames = flash_frames.flat_map { |i, w| [ya.send_command_to(:flash, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

blade_frames = [[0, 0.12], [1, 0.12], [2, 0.16]]
blade_sprite_frames = blade_frames.flat_map { |i, w| [ya.send_command_to(:blade, :set_rect, i * 208, 0, 208, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :flash, Sprite, nil, [:load, 'moves/night_slash', :animation],
                   [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.create_sprite(:viewport, :blade, Sprite, nil, [:load, 'moves/sacred_sword', :animation],
                   [:set_rect, 0, 0, 208, 192], [:zoom=, 0], [:set_origin, 104, 132]),
  ya.resolved(
    ya.tone_animation(0, :flash, ZACIAN_TONE),
    ya.tone_animation(0, :blade, ZACIAN_TONE),
    ya.particle_zoom(0, :flash, :target, 0.9, 0.9),
    ya.particle_on_sprite_command(:flash, :target),
    *flash_sprite_frames,
    # Shrink the flash away rather than leaving it as a static decal while the blade swings.
    ya.particle_zoom(0.08, :flash, :target, 0.9, 0),
    ya.particle_zoom(0, :blade, :target, 1.45, 1.45),
    ya.particle_on_sprite_command(:blade, :target),
    ya.se_play('moves/sacred_sword'),
    *blade_sprite_frames
  ),
  ya.dispose_sprite(:flash),
  ya.dispose_sprite(:blade)
)

animation_target = ya.parallel(
  animation_target,
  # delay:, not a preceding ya.wait — impact_burst carries its own ya.resolved internally, and a
  # wait placed before the call would double that delay (see 00 Helpers/006 ImpactBurst.rb).
  ya.impact_burst(:target, delay: 0.58, tone: [0.7, 0.9, 1]),
  ya.player(ya.wait(0.55), ya.background_dim(0.08, 0, 0.25), ya.background_dim(0.15, 0.25, 0),
           ya.send_command_to(:background, :dim=, 0)),
  ya.player(ya.wait(0.58), ya.sprite_shake(0.35, :target, 6, 5))
)

Battle::MoveAnimation.register_specific_animation(:behemoth_blade, :first_use, animation_user, animation_target)
