ya = Yuki::Animation
# Gunk Shot — a barrage of refuse crashes onto the target, with a screen shake on landing. Anchor
# and sprite sheet differ by user side.
frame_waits = [[0, 0.18], [1, 0.18], [2, 0.18], [3, 0.5], [4, 0.1], [5, 0.1], [6, 0.1], [7, 0.1],
               [6, 0.1], [7, 0.1], [6, 0.1], [7, 0.1], [6, 0.1], [7, 0.1], [6, 0.1], [7, 0.1],
               [6, 0.1], [7, 0.1], [8, 0.1]]

build_bank = lambda do |sheet, origin_x, origin_y|
  sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 90), ya.wait(w)] }

  next ya.player(
    ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, sheet, :animation], [:set_rect, 0, 0, 104, 90], [:zoom=, 0], [:set_origin, origin_x, origin_y]),
    ya.resolved(
      ya.particle_zoom(0, :sprite, :user, 1.35, 1.35),
      ya.particle_on_sprite_command(:sprite, :user),
      ya.se_play('moves/gunk_shot'),
      ya.wait(0.1),
      *sprite_frames
    ),
    ya.dispose_sprite(:sprite)
  )
end

animation_user = ya.parallel(
  ya.user_bank_relative_animation([
    build_bank.call('moves/gunk_shot_0', -20, 90), # bank 0 (player side)
    build_bank.call('moves/gunk_shot_1', 110, 50)  # bank 1 (enemy side)
  ]),
  # The shake lands together with the impact of the projectile.
  ya.player(ya.wait(1.15), ya.battle_screen_shake(4, 0.08, 3))
)
animation_target = ya.wait(0.1)

animation_target = ya.parallel(animation_target, ya.player(ya.wait(1.25), ya.status_tone(1.1, :target, :poison)))

animation_target = ya.parallel(animation_target, ya.impact_burst(:target, delay: 1.2, count: 20, radius: 60, tone: [0.78, 0.26, 0.93]))

Battle::MoveAnimation.register_specific_animation(:gunk_shot, :first_use, animation_user, animation_target)
