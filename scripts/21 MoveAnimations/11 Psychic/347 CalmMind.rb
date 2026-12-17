ya = Yuki::Animation
# Calm Mind — the user gathers its psychic focus (6 frames of 208x192).
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.075], [1, 0.075], [2, 0.075], [3, 0.075], [4, 0.075], [5, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 208, 0, 208, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/calm_mind', :animation], [:set_rect, 0, 0, 208, 192], [:zoom=, 0], [:set_origin, 104, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/calm_mind'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:calm_mind, :first_use, animation_user, animation_target)
