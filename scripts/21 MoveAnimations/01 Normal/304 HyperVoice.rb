ya = Yuki::Animation
# Hyper Voice — overpowering vocal blast from the user, plus its cry; reuses Growl's sheet at a
# larger scale. Registered on the user side, since it's the user's own voice (6 frames, 208x192).
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.1], [1, 0.1], [2, 0.085], [3, 0.085], [4, 0.085], [5, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 208, 0, 208, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/growl', :animation], [:set_rect, 0, 0, 208, 192], [:zoom=, 0], [:set_origin, 104, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.65, 0.65),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.send_command_to(:user, :cry),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:hyper_voice, :first_use, animation_user, animation_target)
