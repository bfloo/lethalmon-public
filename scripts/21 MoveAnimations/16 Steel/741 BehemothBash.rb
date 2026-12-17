ya = Yuki::Animation
# Behemoth Bash (Aegis Maxima) — Zamazenta's signature: its mane hardens into a colossal shield
# that it rams into the target. Spiky Shield's rising-barrier sheet (anchored on the user, for the
# windup) is followed by Heavy Slam's crush sheet (anchored on the target, for the impact), both
# re-tinted steel-blue/white for Zamazenta instead of their usual green/silver.
ZAMAZENTA_TONE = [0.6, 0.78, 0.95, 1]

animation_user = ya.player(ya.wait(0.44), ya.user_lunge(0.35, 26, -13))

windup_frames = [[0, 0.14], [1, 0.2]]
windup_sprite_frames = windup_frames.flat_map { |i, w| [ya.send_command_to(:windup, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

slam_frames = [[0, 0.09], [1, 0.09], [2, 0.09], [3, 0.11]]
slam_sprite_frames = slam_frames.flat_map { |i, w| [ya.send_command_to(:slam, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :windup, Sprite, nil, [:load, 'moves/spiky_shield', :animation],
                   [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 142]),
  ya.create_sprite(:viewport, :slam, Sprite, nil, [:load, 'moves/heavy_slam', :animation],
                   [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.tone_animation(0, :windup, ZAMAZENTA_TONE),
    ya.tone_animation(0, :slam, ZAMAZENTA_TONE),
    ya.particle_zoom(0, :windup, :user, 1.3, 1.3),
    ya.particle_on_sprite_command(:windup, :user),
    ya.se_play('moves/spiky_shield'),
    *windup_sprite_frames,
    # Shrink the raised shield away rather than leaving it as a static decal on the user.
    ya.particle_zoom(0.1, :windup, :user, 1.3, 0),
    ya.particle_zoom(0, :slam, :target, 1.4, 1.4),
    ya.particle_on_sprite_command(:slam, :target),
    ya.se_play('moves/heavy_slam'),
    # The target is crushed under the shield's weight, echoing Heavy Slam's own crush timing.
    ya.parallel(ya.player(*slam_sprite_frames), ya.player(ya.wait(0.1), ya.compress(0.25, :target, 0.18, -0.35)))
  ),
  ya.dispose_sprite(:windup),
  ya.dispose_sprite(:slam)
)

animation_target = ya.parallel(animation_target, ya.impact_burst(:target, delay: 0.82, tone: [0.75, 0.85, 1]))

Battle::MoveAnimation.register_specific_animation(:behemoth_bash, :first_use, animation_user, animation_target)
