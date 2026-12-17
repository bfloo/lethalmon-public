ya = Yuki::Animation
# Uproar — deafening commotion from the user, registered on the user side like Growl
# (9 frames, 208x192).
animation_target = ya.wait(0.1)

frame_waits = [[0, 0.1], [1, 0.1], [2, 0.2], [3, 0.1], [4, 0.1], [5, 0.4], [6, 0.1], [7, 0.1],
               [8, 0.2]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 208, 0, 208, 192), ya.wait(w)] }
# The user compresses horizontally on each voice burst (narrows in width, stretches upward).
# A compression's visible peak sits at the midpoint of its duration, so its length also controls
# when the peak lands — both were tuned together against uproar.ogg's timing.
parallel_to_frames = ya.compress(0.6, :user, -0.22, 0.16, iteration: 3)

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/uproar', :animation], [:set_rect, 0, 0, 208, 192], [:zoom=, 0], [:set_origin, 104, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/uproar'),
    ya.wait(0.1),
    ya.parallel(ya.player(*sprite_frames), parallel_to_frames)
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:uproar, :first_use, animation_user, animation_target)
