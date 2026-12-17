ya = Yuki::Animation
# Quick Attack — the user makes a quick circle around its position, then the impact appears
# on the target. Bank 0 and bank 1 use different circle radii.
DASH_DURATION = 0.4

animation_user = ya.player(
  ya.se_play('moves/quick_attack'),
  ya.user_bank_relative_animation([
    ya.ellipse(DASH_DURATION, :user, 18, 9, turn: 1),  # bank 0
    ya.ellipse(DASH_DURATION, :user, 11, -5, turn: 1)  # bank 1
  ])
)

frame_waits = [[0, 0.1], [1, 0.12], [2, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/quick_attack', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.wait(DASH_DURATION), # wait for the user's circle to finish before the impact
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:quick_attack, :first_use, animation_user, animation_target)
